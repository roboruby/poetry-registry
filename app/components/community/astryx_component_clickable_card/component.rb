# frozen_string_literal: true

module Community
  module AstryxComponentClickableCard
    # A card that is one navigation or action target. It renders Poetry's
    # card, dressed by the card restyle (variant:, elevation: and padding:
    # are its classes), and puts one real control in it, named by label:.
    # With href: that control is an anchor, otherwise a button; either one
    # has a transparent layer over the whole card, so a click anywhere on
    # the card surface is a click on it, Tab reaches it, and the focus ring
    # shows on the card. Buttons, links and fields placed in the content sit
    # above that layer and act on their own. A link follows its address with
    # target:; a button dispatches
    # community--astryx-component-clickable-card:click, or runs the
    # data-action a host sets with cover_attributes:. Hover tints the card
    # on a device that hovers and a press tints it deeper; neither shows
    # while it is disabled. disabled: true keeps the card's tab stop, marks
    # it aria-disabled and drops the destination, so it does nothing.
    #
    # The original lays a visually hidden anchor or button in the card and
    # forwards clicks on the surface to it. Here the control's own ::after
    # covers the card, so no script is needed for a link. The original's
    # touch press controller and its press-release fade are left out.
    #
    # Adapted from Astryx's ClickableCard (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/ClickableCard/ClickableCard.tsx and
    # hooks/useClickableContainer.ts at v0.7.22.
    #
    # @example A card that navigates, with a button that acts on its own
    #   <%= astryx_component_clickable_card(label: "Product", href: product_path(@product), class: "w-80") do %>
    #     <h3 class="text-[1.0625rem]/6 font-semibold"><%= @product.name %></h3>
    #     <%= poetry_button(variant: :secondary) { "Add to cart" } %>
    #   <% end %>
    # @example A card that acts
    #   <%= astryx_component_clickable_card(label: "Open modal", elevation: :low,
    #                                       cover_attributes: { data: { action: "community--astryx-component-clickable-card:click->modal#open" } }) do %>
    #     Click anywhere to open
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_clickable_card

      VARIANTS = %i[default transparent muted blue cyan gray green orange pink purple red teal yellow].freeze
      ELEVATIONS = %i[none low med high].freeze
      PADDINGS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze

      AGENT_RULES = [
        "label: names the card for what it opens (\"Settings\"); it is required and is the one control's accessible name.",
        "href: makes the card a link; without it the card is a button that dispatches community--astryx-component-clickable-card:click.",
        "Width, height and maximum width are classes (w-80, h-40, max-w-full); the content goes in the block.",
        "Buttons and links in the content act on their own; never nest a second card-wide link."
      ].freeze

      requires_content "the card's content"

      use_stimulus do
        on :cover do
          controller :"community--astryx-component-clickable-card" do
            register
            action :press, on: :click
          end
        end
      end

      option :label, :string, required: true, doc: "The card's accessible name: what it opens or does."
      option :href, :string, doc: "The destination. With it the card is a link; without it, a button."
      option :target, :string, doc: "The link's target (_self by default, _blank for a new tab); only with href:."
      option :disabled, :boolean, default: false,
                                  doc: "Keeps the card's tab stop, marks it aria-disabled and does nothing when activated."
      option :padding, ActiveModel::Type::Value.new, default: 4,
                                                     doc: "The padding step of the spacing scale: 0, 0.5, 1, 1.5, 2, 3, 4 (16px), 5, 6, 8 or 10."
      option :variant, :symbol, default: :default,
                                doc: "The fill: default (bordered), transparent, muted or a palette tint."
      option :elevation, :symbol, default: :none, doc: "The resting shadow: none, low, med or high."
      option :cover_attributes, ActiveModel::Type::Value.new, default: {},
                                                              doc: "Attributes for the card's control (a data-action, an aria-describedby)."

      validates :variant, inclusion: { in: VARIANTS }
      validates :elevation, inclusion: { in: ELEVATIONS }
      validate :padding_is_a_step

      part "astryx-component-clickable-card", "The wrapper around Poetry's card; carries the width, height and " \
                                               "classes the host gives",
           states: {
             "data-disabled" => "present while the card is disabled",
             "data-variant" => { condition: "the card's fill", values: VARIANTS.map(&:to_s) }
           }
      part "astryx-component-clickable-card-cover", "The card's one control, an anchor or a button named by " \
                                                    "label:; its ::after covers the card. aria-disabled=\"true\" " \
                                                    "while the card is disabled"

      # Enforces the content.
      # @api private
      def before_render
        ensure_content!
      end

      # The wrapper, around Poetry's card holding the control and the content.
      # @api private
      def call
        card = render(Poetry::Ui::Card::Component.new(class: card_classes)) { safe_join([ cover, content ]) }
        element_tag(:div, card, **root_attributes)
      end

      # The wrapper's attributes: the state the stylesheet reads.
      def root_attributes
        own = { "data-variant" => variant.to_s }
        own["data-disabled"] = "" if disabled
        super(own)
      end

      private

      def link? = href.present?

      # The card restyle's classes for the variant, elevation and padding.
      def card_classes
        classes = [ css(:card) ]
        classes << "astryx-component-card-#{variant}" unless variant == :default
        classes << "astryx-component-card-elevation-#{elevation}" unless elevation == :none
        classes << "astryx-component-card-padding-#{padding.to_s.tr('.', '-')}" unless padding.to_f == 4
        classes.join(" ")
      end

      # One real control: an anchor for a destination, a button otherwise.
      # Disabled it stays a tab stop, with no destination and no action.
      def cover
        host = (cover_attributes || {}).to_h.deep_symbolize_keys
        base = element_attributes(:cover, { "aria-label" => label }, stimulus: (link? || disabled ? false : nil))
        base = Poetry::Core::HTML::Attributes.merged(base, host)
        return element_tag(:button, "", **base, type: "button", "aria-disabled": (disabled || nil)) unless link?

        if disabled
          element_tag(:a, "", **base, role: "link", "aria-disabled": "true", tabindex: 0)
        else
          element_tag(:a, "", **base, href: href, target: target.presence, rel: (target == "_blank" ? "noopener noreferrer" : nil))
        end
      end

      def padding_is_a_step
        errors.add(:padding, "must be one of #{PADDINGS.join(', ')}") unless PADDINGS.include?(padding.to_f) || PADDINGS.include?(padding.to_i)
      end
    end
  end
end
