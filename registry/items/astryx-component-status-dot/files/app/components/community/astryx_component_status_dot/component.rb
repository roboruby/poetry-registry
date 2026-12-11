# frozen_string_literal: true

module Community
  module AstryxComponentStatusDot
    # A small coloured dot that says a status: online or away, healthy or
    # degraded. Fixed 8px and round, in one of five variants (success,
    # warning, error, accent, neutral), pulsing when it marks live activity.
    # It is one image named by label:. A block draws an icon in the dot's
    # field, and tooltip: explains the status on hover in Poetry's tooltip.
    #
    # Adapted from Astryx's StatusDot (MIT, Copyright (c) 2026 Meta
    # Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/StatusDot/StatusDot.tsx at v0.7.22.
    #
    # @example A dot beside its visible label, and a pulsing one
    #   <span class="inline-flex items-center gap-2">
    #     <%= astryx_component_status_dot(variant: :success, label: "Online") %>
    #     Online
    #   </span>
    #   <%= astryx_component_status_dot(variant: :error, label: "Live", pulsing: true) %>
    class Component < Poetry::Core::Component
      helper :astryx_component_status_dot

      VARIANTS = %i[success warning error accent neutral].freeze

      AGENT_RULES = [
        "Colour alone does not carry meaning: put the dot beside visible text that says the status, or pass a different icon block per variant.",
        "label: is required: it names the dot for a screen reader. Make it the status (Online), not the word dot.",
        "tooltip: puts the dot in a div, so it cannot sit inside a <p>; use a flex row or a span row round it."
      ].freeze

      option :variant, :symbol, default: :neutral, doc: "success, warning, error, accent or neutral."
      option :label, :string, doc: "The status, as the dot's accessible name. Always give it."
      option :pulsing, :boolean, default: false, doc: "Fade the dot between full and half strength every 2s; still under reduced motion."
      option :tooltip, :string, doc: "Text shown on hover above the dot, 4px away. Blank shows none."

      validates :variant, inclusion: { in: VARIANTS }

      part "astryx-component-status-dot", "The dot: a span with role img, 8px by 8px. With tooltip: it is the tooltip's trigger (slot tooltip-trigger), found by its class",
           states: {
             "data-variant" => { condition: "always", values: VARIANTS.map(&:to_s) },
             "data-pulsing" => "set while the dot pulses"
           }
      part "astryx-component-status-dot-icon", "The block's icon, drawn in the dot's field and hidden from assistive tech"

      # The dot, inside a tooltip when tooltip: is given.
      # @api private
      def call
        return dot(nil) if tooltip.blank?

        render(Poetry::Ui::Tooltip::Component.new(side: :top, side_offset: 4, delay_duration: 200, class: css(:tooltip),
                                                  content_class: css(:bubble))) do |tip|
          tip.with_trigger(compose: true) { |wiring| dot(wiring) }
          tooltip
        end
      end

      # The dot's attributes: its variant and pulse as data attributes the
      # stylesheet reads, its role and its name.
      # @api private
      def root_attributes(attrs = {})
        attrs = attrs.merge("role" => "img", "aria-label" => label, "data-variant" => variant.to_s)
        attrs = attrs.merge("data-pulsing" => "") if pulsing
        super(attrs)
      end

      private

      # A tooltip's wiring comes last and its trigger slot replaces the
      # dot's; the dot is found by its class.
      def dot(wiring)
        own = wiring ? root_attributes.except("data-slot") : root_attributes
        attrs = wiring ? Poetry::Core::HTML::Attributes.merged(own, wiring) : own
        element_tag(:span, icon, **attrs.symbolize_keys)
      end

      def icon
        return "".html_safe unless content.present?

        content_tag(:span, content, class: css(:icon), "data-slot": "astryx-component-status-dot-icon", "aria-hidden": "true")
      end
    end
  end
end
