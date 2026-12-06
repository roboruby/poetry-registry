# frozen_string_literal: true

module Community
  module MagicuiPulsatingButton
    # A button that sends out a soft ring from behind its face, to draw the
    # eye: :pulse breathes a ring out and back, :ripple sends a ring that
    # fades as it spreads. The ring takes the button's own background (the
    # theme's primary) unless pulse_color: names another colour. The motion
    # is a CSS keyframe and holds still under reduced motion.
    #
    # Adapted from Magic UI's pulsating-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original reads the
    # button's computed background in JavaScript to colour the ring; here
    # the ring is the theme token itself, so no script runs.
    #
    # @example A call to action
    #   <%= magicui_pulsating_button { "Get started" } %>
    # @example A green ripple
    #   <%= magicui_pulsating_button(variant: :ripple, pulse_color: "var(--chart-2)") { "Subscribe" } %>
    class Component < Poetry::Core::Component
      helper :magicui_pulsating_button

      VARIANTS = %i[pulse ripple].freeze
      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block.",
        "pulse_color: is any CSS colour; without it the ring follows the button's primary background.",
        "duration: and distance: take CSS lengths (\"1.5s\", \"8px\"). A form submit passes type: :submit."
      ].freeze

      style :variant, default: :pulse, required: true, variants: VARIANTS,
                      doc: "pulse breathes a ring out and back; ripple sends a ring that fades as it spreads."

      option :pulse_color, :string, doc: "Any CSS colour for the ring; defaults to the button's primary background."
      option :duration, :string, default: "1.5s", doc: "One cycle of the ring, as a CSS time."
      option :distance, :string, default: "8px", doc: "How far the ring spreads, as a CSS length."
      option :type, :symbol, default: :button, doc: "The native button type."
      option :disabled, :boolean, default: false, doc: "Disables the button natively."

      validates :type, inclusion: { in: TYPES }

      part "magicui-pulsating-button", "The button; --duration, --distance and --pulse-color ride here as inline custom properties"
      part "magicui-pulsating-button-label", "The label above the ring"
      part "magicui-pulsating-button-ring", "The decorative layer the ring animates on"

      # The root: a <button> with its type and the ring's custom properties.
      def root_attributes
        vars = [ ("--pulse-color: #{pulse_color}" if pulse_color.present?), "--duration: #{duration}", "--distance: #{distance}" ].compact.join("; ")
        super("type" => type, "disabled" => (disabled || nil), "style" => vars)
      end

      # The ring layer's classes: the layer that fills the button (absolute,
      # inset, the button's corners and background) and the chosen variant's
      # keyframe. A "class" given to element_attributes replaces the part's
      # own, so both go in together.
      # @api private
      def ring_class = class_names(css(:ring), css(:"ring_#{variant}"))

      private :ring_class
    end
  end
end
