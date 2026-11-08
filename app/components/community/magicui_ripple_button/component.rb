# frozen_string_literal: true

module Community
  module MagicuiRippleButton
    # A button that sends a ripple out from the point you press: a circle
    # the size of the button's longer side grows from the pointer and fades.
    # The button and its label are rendered on the server; a Stimulus
    # controller adds the ripple on click, so without script it is a plain
    # button. Keyboard activation ripples from the centre. The ripple holds
    # still (none is drawn) under reduced motion.
    #
    # Adapted from Magic UI's ripple-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example A call to action
    #   <%= magicui_ripple_button { "Click me" } %>
    # @example A coloured ripple, slower
    #   <%= magicui_ripple_button(ripple_color: "var(--chart-2)", duration: 900) { "Subscribe" } %>
    class Component < Poetry::Core::Component
      helper :magicui_ripple_button

      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; with none the button reads \"Button\".",
        "ripple_color: is any CSS colour, default currentColor; duration: is milliseconds.",
        "In a form pass type: :submit. Never inline JavaScript."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--magicui-ripple-button" do
            register
            value :duration, from: :duration
            value :color, from: :ripple_color
            action :ripple, on: :click
          end
        end
        on :layer do
          controller :"community--magicui-ripple-button" do
            target :layer
          end
        end
      end

      option :ripple_color, :string, default: "currentColor", doc: "The ripple's colour, any CSS colour."
      option :duration, :integer, default: 600, doc: "How long a ripple lasts, in milliseconds."
      option :type, :symbol, default: :button, doc: "The native button type."
      option :disabled, :boolean, default: false, doc: "Disables the button."

      validates :type, inclusion: { in: TYPES }

      part "magicui-ripple-button", "The button"
      part "magicui-ripple-button-label", "The label, above the ripples"
      part "magicui-ripple-button-layer", "The layer the ripples are drawn in"

      def root_attributes
        super("type" => type, "disabled" => (disabled || nil))
      end

      # @api private
      def label_text = content.presence || t("community.magicui_ripple_button.label", default: "Button")

      private :label_text
    end
  end
end
