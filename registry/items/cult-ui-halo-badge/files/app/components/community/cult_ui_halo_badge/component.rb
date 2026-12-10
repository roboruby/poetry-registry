# frozen_string_literal: true

module Community
  module CultUiHaloBadge
    # A small status pill on an animated gradient rim: three blurred blobs
    # travel along the bottom of a 1px frame behind a frosted surface with a
    # layered shadow and a soft underglow. Hovering the badge brightens the
    # rim, firms the fill and deepens the border and shadow. live: puts a
    # pulsing status dot before the label, tabular_nums: keeps digits a
    # steady width (a single digit sits in a circle). The ghost and link
    # variants are not chromed: they render as Poetry's plain badge. All of
    # it is CSS. Under reduced motion the blobs hold still, the rim is a
    # little dimmer and the dot stays lit.
    #
    # Adapted from cult-ui's halo-badge (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A live badge and a count
    #   <%= cult_ui_halo_badge(live: true, variant: :outline) { "Live" } %>
    #   <%= cult_ui_halo_badge(variant: :secondary, tabular_nums: true) { "12" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_halo_badge

      requires_content "the badge's label"

      VARIANTS = %i[default secondary destructive outline ghost link].freeze
      CHROMED_VARIANTS = %i[default secondary destructive outline].freeze

      AGENT_RULES = [
        "The label is the block: cult_ui_halo_badge(variant: :secondary) { \"Beta\" }.",
        "variant: is default, secondary, destructive or outline for the rimmed pill; ghost and link render as Poetry's plain badge.",
        "A count is tabular_nums: true with the number as the label; one digit becomes a circle."
      ].freeze

      style :variant, default: :default, required: true, variants: VARIANTS,
                      doc: "default, secondary, destructive and outline are rimmed; ghost and link are Poetry's plain badge."

      option :live, :boolean, default: false,
                              doc: "A leading status dot that pulses (held lit under reduced motion)."
      option :tabular_nums, :boolean, default: false,
                                      doc: "Tabular figures; a single-digit label becomes a 20px circle, more digits keep a 20px minimum width."
      option :translucent, :boolean, default: true,
                                     doc: "A frosted surface with the underglow behind it; false paints it solid in the card colour."
      option :interactive, :boolean, default: true,
                                     doc: "Hovering the badge brightens the rim, firms the fill and deepens the border and shadow."
      option :press_scale, :boolean, default: true,
                                     doc: "A small scale-down while the badge is pressed (needs interactive:)."

      part "cult-ui-halo-badge", "The root",
           states: {
             "data-variant" => { condition: "always - the variant", values: VARIANTS.map(&:to_s) },
             "data-translucent" => { condition: "always - translucent:", values: %w[true false] },
             "data-interactive" => { condition: "always - interactive:", values: %w[true false] }
           }
      part "cult-ui-halo-badge-underglow", "The ambient glow behind the pill, clipped to it, when translucent"
      part "cult-ui-halo-badge-underglow-layers", "The glow's two ramps, dimmed under reduced motion"
      part "cult-ui-halo-badge-underglow-warm", "The warm radial ramp"
      part "cult-ui-halo-badge-underglow-cool", "The cool radial ramp"
      part "cult-ui-halo-badge-frame", "The 1px frame the rim shows through"
      part "cult-ui-halo-badge-rim", "The rim layer, clipped to the pill"
      part "cult-ui-halo-badge-glow", "The rim's bottom half: its opacity rises while the badge is hovered"
      part "cult-ui-halo-badge-blob-primary", "The widest blob, travelling over 6 seconds"
      part "cult-ui-halo-badge-blob-secondary", "The warm blob, travelling over 5 seconds"
      part "cult-ui-halo-badge-blob-tertiary", "The cool blob, travelling over 4 seconds"
      part "cult-ui-halo-badge-surface", "The frosted pill holding the dot and the label",
           states: { "data-shape" => { condition: "always - label, circle or count", values: %w[label circle count] } }
      part "cult-ui-halo-badge-body", "The label"
      part "cult-ui-halo-badge-dot", "The live dot"

      def root_attributes
        super("data-variant" => variant.to_s, "data-translucent" => translucent.to_s,
              "data-interactive" => interactive.to_s)
      end

      private

      def chromed? = CHROMED_VARIANTS.include?(variant.to_sym)

      # The length of a plain text label, nil when the label holds markup.
      def label_length
        text = content.to_s.strip
        return if text.empty? || text.include?("<")

        CGI.unescapeHTML(text).length
      end

      def shape
        return :label unless tabular_nums && !live && label_length

        label_length == 1 ? :circle : :count
      end

      def underglow
        layers = element_tag(:span, safe_join(%i[underglow_warm underglow_cool].map { element_tag(:span, "", **element_attributes(_1)) }),
                             **element_attributes(:underglow_layers))
        element_tag(:span, layers, **element_attributes(:underglow, { "aria-hidden" => "true" }))
      end

      def rim
        blobs = %i[blob_primary blob_secondary blob_tertiary].map { element_tag(:span, "", **element_attributes(_1)) }
        element_tag(:span, element_tag(:span, safe_join(blobs), **element_attributes(:glow)),
                    **element_attributes(:rim, { "aria-hidden" => "true" }))
      end

      def surface_attributes
        element_attributes(:surface, {
          "data-shape" => shape.to_s,
          "class" => classnames(css(:surface), css(:"surface_variant_#{variant}"), css(:"surface_shape_#{shape}"),
                                (css(:surface_interactive) if interactive),
                                (css(:surface_press) if interactive && press_scale),
                                (css(:surface_translucent) if translucent))
        })
      end

      def dot = element_tag(:span, "", **element_attributes(:dot, { "aria-hidden" => "true" }))

      def body
        element_tag(:span, content, **element_attributes(:body, {
          "class" => classnames(css(:body), (css(:body_tabular) if tabular_nums), (css(:body_live) if live))
        }))
      end
    end
  end
end
