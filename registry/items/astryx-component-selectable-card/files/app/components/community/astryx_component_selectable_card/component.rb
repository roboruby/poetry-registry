# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCard
    # A card that toggles between selected and unselected. It renders
    # Poetry's card, dressed by the card restyle (variant:, elevation: and
    # padding: are its classes), and puts one real checkbox in it, named by
    # label:, laid transparent over the whole card. The input gives the card
    # its role, its name, its checked state and its tab stop, so a click
    # anywhere on the card and Space toggle it with no script; the card
    # surface itself has no role and no tabindex. Buttons, links and fields
    # placed in the content sit above the input and act on their own.
    # Selected, the card's border and an inset 2px ring take the accent
    # colour (a palette variant rings in its own hue) on top of any
    # elevation, and the focus ring is drawn on the card while the input has
    # keyboard focus. The controller adds Enter, which toggles as Space does,
    # holds a disabled card still, and dispatches
    # community--astryx-component-selectable-card:change with
    # { selected, value } beside the input's native change event.
    #
    # The seat a card group uses: type: :radio makes the input a radio, which
    # never deselects itself; name: and value: post it with the host's form
    # (cards sharing name: "addons[]" post one entry for each selected card,
    # a radio its value under its name); selected: and disabled:. A disabled
    # checkbox card is detached from the form (form=""), so it posts nothing.
    # detached: true takes the input out of the host's form, so it posts
    # nothing; a card group sets it on a radio that must not post.
    #
    # The original hides its input and forwards clicks on the card to it.
    # Here the input itself covers the card, so text inside the card cannot
    # be selected by dragging. The original's touch press controller and its
    # release fade are left out.
    #
    # Adapted from Astryx's SelectableCard (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/SelectableCard/SelectableCard.tsx and
    # hooks/useClickableContainer.ts at v0.7.22.
    #
    # @example Add-ons a host posts as addons[]
    #   <%= form_with url: subscription_path, method: :patch do %>
    #     <% addons.each do |addon| %>
    #       <%= astryx_component_selectable_card(label: addon.name, name: "addons[]", value: addon.id,
    #                                            selected: @subscription.addon_ids.include?(addon.id), class: "w-45") do %>
    #         <strong><%= addon.name %></strong>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example One choice of two, posted as plan
    #   <%= astryx_component_selectable_card(label: "Monthly", type: :radio, name: "plan", value: "monthly", selected: true) do %>
    #     Monthly
    #   <% end %>
    #   <%= astryx_component_selectable_card(label: "Yearly", type: :radio, name: "plan", value: "yearly") do %>
    #     Yearly
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_selectable_card

      VARIANTS = %i[default transparent muted blue cyan gray green orange pink purple red teal yellow].freeze
      TYPES = %i[checkbox radio].freeze
      ELEVATIONS = %i[none low med high].freeze
      PADDINGS = [ 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10 ].freeze
      # A theme may add a variant of its own: a lowercase word, put on the
      # card as astryx-component-card-<word> for the theme's rule to paint.
      VARIANT_NAME = /\A[a-z][a-z0-9_-]*\z/

      AGENT_RULES = [
        "label: names the option the card stands for (\"Daily backups\"); it is required and is the input's accessible name.",
        "For several choices give each card the same name: (\"addons[]\") and its own value:; for one choice pass type: :radio.",
        "Width, height and maximum width are classes (w-45, h-40, max-w-full); the content goes in the block.",
        "Buttons and links in the content act on their own and never toggle the card."
      ].freeze

      requires_content "the card's content"

      use_stimulus do
        on :input do
          controller :"community--astryx-component-selectable-card" do
            register
            action :press, on: :click
            action :key, on: :keydown
            action :changed, on: :change
          end
        end
      end

      option :label, :string, required: true, doc: "The input's accessible name: the option the card stands for."
      option :selected, :boolean, default: false, doc: "Renders the card selected (the input checked)."
      option :type, :symbol, default: :checkbox,
                             doc: "checkbox (toggles) or radio (one choice of the cards sharing its name; never deselects itself)."
      option :name, :string, doc: "The input's name, posted with the host's form; share \"addons[]\" for several choices."
      option :value, :string, doc: "The input's value, posted under name: and carried by the change event."
      option :disabled, :boolean, default: false,
                                  doc: "Keeps the tab stop, marks the input aria-disabled, ignores clicks, Space and Enter."
      option :detached, :boolean, default: false,
                                  doc: "true takes the input out of the host's form (form=\"\"), so it posts nothing; " \
                                       "a card group sets it on a radio that must not post."
      option :padding, ActiveModel::Type::Value.new, default: 4,
                                                     doc: "The padding step of the spacing scale: 0, 0.5, 1, 1.5, 2, 3, 4 (16px), 5, 6, 8 or 10."
      option :variant, :symbol, default: :default,
                                doc: "The fill: default (bordered), transparent, muted, a palette tint, or a theme's own."
      option :elevation, :symbol, default: :none, doc: "The resting shadow: none, low, med or high; the ring composes on top."

      validates :type, inclusion: { in: TYPES }
      validates :elevation, inclusion: { in: ELEVATIONS }
      validate :variant_is_a_name
      validate :padding_is_a_step

      part "astryx-component-selectable-card", "The wrapper around Poetry's card; carries the width, height and " \
                                                "classes the host gives",
           states: {
             "data-disabled" => "present while the card is disabled",
             "data-type" => { condition: "the input's type", values: TYPES.map(&:to_s) },
             "data-variant" => { condition: "the card's fill (or a theme's own variant)", values: VARIANTS.map(&:to_s) }
           },
           vars: {
             "--selectable-card-ring-color" => "The selection ring of a theme's own variant (the accent by " \
                                               "default); the built-in variants ring in their own colours"
           }
      part "astryx-component-selectable-card-input", "The card's checkbox or radio, named by label:, laid " \
                                                     "transparent over the card; aria-disabled=\"true\" while " \
                                                     "the card is disabled"

      # Enforces the content.
      # @api private
      def before_render
        ensure_content!
      end

      # The wrapper, around Poetry's card holding the input and the content.
      # @api private
      def call
        card = render(Poetry::Ui::Card::Component.new(class: card_classes)) { safe_join([ input, content ]) }
        element_tag(:div, card, **root_attributes)
      end

      # The wrapper's attributes: the state the stylesheet reads. The
      # selection is the input's own (:checked), never written here.
      def root_attributes
        own = { "data-variant" => variant.to_s, "data-type" => type.to_s }
        own["data-disabled"] = "" if disabled
        super(own)
      end

      private

      # The card restyle's classes for the variant, elevation and padding.
      def card_classes
        classes = [ css(:card) ]
        classes << "astryx-component-card-#{variant.to_s.tr('_', '-')}" unless variant == :default
        classes << "astryx-component-card-elevation-#{elevation}" unless elevation == :none
        classes << "astryx-component-card-padding-#{padding.to_s.tr('.', '-')}" unless padding.to_f == 4
        classes.join(" ")
      end

      # The one real control. Disabled it stays a tab stop; a detached input
      # and a disabled named checkbox leave the form, so they post nothing.
      def input
        attrs = {
          "type" => type.to_s,
          "aria-label" => label,
          "name" => name.presence,
          "value" => value,
          "checked" => (true if selected),
          "aria-disabled" => ("true" if disabled)
        }.compact
        attrs["form"] = "" if detached || (disabled && type == :checkbox && name.present?)
        element_tag(:input, **element_attributes(:input, attrs))
      end

      def variant_is_a_name
        errors.add(:variant, "must be a lowercase word") unless VARIANT_NAME.match?(variant.to_s)
      end

      def padding_is_a_step
        errors.add(:padding, "must be one of #{PADDINGS.join(', ')}") unless PADDINGS.include?(padding.to_f) || PADDINGS.include?(padding.to_i)
      end
    end
  end
end
