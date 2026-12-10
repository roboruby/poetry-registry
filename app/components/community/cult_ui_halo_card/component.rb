# frozen_string_literal: true

module Community
  module CultUiHaloCard
    # A card on an animated gradient rim: three blurred blobs travel along
    # the bottom of a 1px frame behind a frosted surface with a layered
    # shadow. While the pointer is over the card or focus is inside it, the
    # rim brightens, the fill firms up, the border and shadow deepen, and a
    # light runs along the rim; it pauses where it is when the card is left
    # and goes on from there next time. All of it is CSS. Under reduced
    # motion the blobs hold still, the rim is a little dimmer and the light
    # is not drawn. Slots fill a header (title, description, a corner
    # action), the block is the body and a footer holds the actions;
    # card.button gives them the card's buttons.
    #
    # Adapted from cult-ui's halo-card (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A card with a corner action and footer buttons
    #   <%= cult_ui_halo_card(label: "Invite") do |card| %>
    #     <% card.with_title { "Invite your team" } %>
    #     <% card.with_description { "They join with their own sign-in." } %>
    #     <% card.with_action do %>
    #       <%= card.button(variant: :secondary, size: :icon, label: "More options") { poetry_icon(name: :ellipsis) } %>
    #     <% end %>
    #     <p>Three seats left on this plan.</p>
    #     <% card.with_footer do %>
    #       <%= card.button(variant: :secondary) { "Cancel" } %>
    #       <%= card.button(type: :submit) { "Send invites" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_card

      PADDINGS = %i[none sm md lg].freeze
      BUTTON_VARIANTS = %i[primary secondary].freeze
      BUTTON_SIZES = %i[default icon].freeze

      AGENT_RULES = [
        "Compose with the slots: with_title, with_description and with_action fill the header, the block is the body, " \
        "with_footer(class:) holds the actions.",
        "Buttons inside the card are card.button(variant: :primary or :secondary, size: :default or :icon) with " \
        "poetry_button's options (type:, href:, disabled:, label:); an icon-only button needs label:.",
        "label: names the card for screen readers (role group); give each card on a page its own."
      ].freeze

      renders_one :title, doc: "The heading, an h3."
      renders_one :description, doc: "The muted paragraph under the title."
      renders_one :action, doc: "The header's corner control, beside the title and description (a card.button)."
      renders_one :footer,
                  doc: "The bottom row of actions, aligned to the end. class: merges into the row " \
                       "(justify-between spreads two buttons); other options ride onto it.",
                  renders: lambda { |**options, &block|
                    @footer_options = options
                    @footer_block = block
                    nil
                  }

      style :padding, default: :md, required: true, variants: PADDINGS,
                      doc: "The space inside the surface: none, sm (16px), md (24px) or lg (32px)."

      option :translucent, :boolean, default: true,
                                     doc: "A frosted surface the rim shows through; false paints it solid in the card colour."
      option :interactive, :boolean, default: true,
                                     doc: "Hover and focus inside light the rim, firm the fill, deepen the border and run " \
                                          "the light along the rim; false keeps the card at rest."
      option :label, :string, doc: "The card's accessible name; \"Card\" when blank."

      part "cult-ui-halo-card", "The root, a group named by label:",
           states: {
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-interactive" => { condition: "always - interactive:", values: %w[true false] }
           }
      part "cult-ui-halo-card-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-card-rim", "The rim layer, clipped to the frame's corners"
      part "cult-ui-halo-card-glow", "The rim's bottom 58%: its opacity rises while the card is lit"
      part "cult-ui-halo-card-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-card-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-card-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-halo-card-surface", "The surface holding the header, the body and the footer"
      part "cult-ui-halo-card-trail", "The light along the rim, rendered when interactive:"
      part "cult-ui-halo-card-trail-band", "The band the light shows in, masked to the frame's border"
      part "cult-ui-halo-card-trail-bloom", "The light's soft bloom"
      part "cult-ui-halo-card-trail-bloom-fill", "The bloom's gradient"
      part "cult-ui-halo-card-trail-core", "The light's brighter core"
      part "cult-ui-halo-card-trail-core-fill", "The core's gradient"
      part "cult-ui-halo-card-header", "The title grid; a corner action takes a second column"
      part "cult-ui-halo-card-title", "The heading"
      part "cult-ui-halo-card-description", "The muted paragraph under the title"
      part "cult-ui-halo-card-action", "The header's corner control"
      part "cult-ui-halo-card-content", "The body, rendered when the block gives content"
      part "cult-ui-halo-card-footer", "The bottom row of actions"
      part "cult-ui-halo-card-button", "A card.button's wrapper",
           states: { "data-variant" => { condition: "always - the button's variant", values: %w[primary secondary] } }
      part "cult-ui-halo-card-button-frame", "A primary button's pill frame"
      part "cult-ui-halo-card-button-rim", "A primary button's rim, clipped to the pill"
      part "cult-ui-halo-card-button-glow", "The rim's bottom half: its opacity rises while the button is hovered or focused"
      part "cult-ui-halo-card-button-blob-primary", "The button rim's widest blob"
      part "cult-ui-halo-card-button-blob-secondary", "The button rim's warm blob"
      part "cult-ui-halo-card-button-blob-tertiary", "The button rim's cool blob"
      part "cult-ui-halo-card-button-ring", "A secondary button's fixed gradient ring"

      # The root: a named group, with the two options the stylesheet reads.
      def root_attributes
        super("role" => "group", "aria-label" => accessible_label,
              "data-translucent" => translucent.to_s, "data-interactive" => interactive.to_s)
      end

      # A button for the card, on Poetry's button: :primary sits on a pill
      # rim of the card's blobs over a frosted fill, :secondary is a muted
      # pill on a fixed gradient ring. size: :icon is a 44px circle and
      # needs label:. Every other keyword (type:, href:, disabled:,
      # loading:, label:, data:, class:) goes to the button; the block is
      # its content.
      #
      # @param variant [Symbol] :primary or :secondary
      # @param size [Symbol] :default or :icon
      # @return [ActiveSupport::SafeBuffer] the button in its wrapper
      def button(variant: :primary, size: :default, **options, &)
        raise ArgumentError, "card.button variant: is :primary or :secondary" unless BUTTON_VARIANTS.include?(variant)
        raise ArgumentError, "card.button size: is :default or :icon" unless BUTTON_SIZES.include?(size)

        face = render(Poetry::Ui::Button::Component.new(**button_options(variant, size, options)), &)
        inner = if variant == :primary
          element_tag(:div, safe_join([ rim(:button), face ]), **element_attributes(:button_frame))
        else
          element_tag(:div, face, **element_attributes(:button_ring))
        end
        element_tag(:div, inner, **element_attributes(:button, { "data-variant" => variant.to_s }))
      end

      private

      attr_reader :footer_block

      def accessible_label = label.presence || t("community.cult_ui_halo_card.label", default: "Card")

      # The rim's layer of three blobs, for the card or (prefix :button) a primary button.
      def rim(prefix = nil)
        part = ->(name) { prefix ? :"#{prefix}_#{name}" : name }
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:div, "", **element_attributes(part.(_1))) }
        element_tag(:div, element_tag(:div, safe_join(blobs), **element_attributes(part.(:glow))),
                    **element_attributes(part.(:rim), { "aria-hidden" => "true" }))
      end

      def trail
        lights = %i[bloom core].map do |name|
          element_tag(:div, element_tag(:div, "", **element_attributes(:"trail_#{name}_fill")), **element_attributes(:"trail_#{name}"))
        end
        element_tag(:div, element_tag(:div, safe_join(lights), **element_attributes(:trail_band)),
                    **element_attributes(:trail, { "aria-hidden" => "true" }))
      end

      def surface_attributes
        element_attributes(:surface, {
          "class" => classnames(css(:surface), (css(:"surface_padding_#{padding}") unless padding == :none),
                                (css(:surface_translucent) if translucent), (css(:surface_interactive) if interactive))
        })
      end

      def header? = title? || description? || action?

      def header_class
        classnames(css(:header), (css(:header_with_action) if action?), (css(:header_with_description) if description?))
      end

      def footer_attributes
        options = (@footer_options || {}).dup
        element_attributes(:footer, { "class" => css(:footer, class: options.delete(:class)) }.merge(options))
      end

      # Poetry's button, quiet in every theme, wearing the face's classes
      # for the variant and size; a caller's class: is merged in last.
      def button_options(variant, size, options)
        options.except(:class).merge(
          variant: :ghost, size: size == :icon ? :icon : :default,
          class: classnames(css(:button_face), css(:"button_face_#{variant}"), css(:"button_face_#{size}"), options[:class])
        )
      end
    end
  end
end
