# frozen_string_literal: true

module Community
  module MagicuiShinyButton
    # A bordered, uppercase button that a slow band of light sweeps across
    # every few seconds: the label fades through a gap in its mask as the
    # band passes. It pops in once on load and sinks a little while
    # pressed. All of it is CSS: a registered custom property drives the
    # mask, so no script runs, and under reduced motion the button rests
    # with its label fully shown.
    #
    # Adapted from Magic UI's shiny-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original springs a
    # value in script; here the spring is a keyframe whose easing is
    # the same spring (a linear() curve over the 3.3 s the original's runs)
    # and the one-second rest the original repeats with. The original's
    # code also asks for a band on its outline and a glow in dark mode,
    # but writes both in a form the browser drops, so its page draws
    # neither; this draws what that page shows.
    #
    # @example A call to action
    #   <%= magicui_shiny_button { "Get started" } %>
    # @example Inside a form
    #   <%= magicui_shiny_button(type: :submit) { "Subscribe" } %>
    class Component < Poetry::Core::Component
      helper :magicui_shiny_button

      TYPES = %i[button submit reset].freeze

      AGENT_RULES = [
        "The visible text is the content block; it renders uppercase.",
        "A form submit passes type: :submit. The label takes the theme's foreground token; the border is the theme's."
      ].freeze

      option :type, :symbol, default: :button, doc: "The native button type."
      option :disabled, :boolean, default: false, doc: "Disables the button natively."

      validates :type, inclusion: { in: TYPES }

      part "magicui-shiny-button", "The button; it runs the sweep and the pop-in"
      part "magicui-shiny-button-label", "The uppercase label, masked by the sweep"

      # The root: a <button> with its type.
      def root_attributes
        super("type" => type, "disabled" => (disabled || nil))
      end
    end
  end
end
