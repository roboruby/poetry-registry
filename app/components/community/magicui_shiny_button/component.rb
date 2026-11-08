# frozen_string_literal: true

module Community
  module MagicuiShinyButton
    # A bordered, uppercase button that a slow band of light sweeps across
    # every few seconds: the label fades through a gap in its mask and the
    # outline brightens as the band passes. In dark mode the face carries a
    # faint primary glow from the top edge. It pops in once on load and
    # sinks a little while pressed. All of it is CSS: a registered custom
    # property drives both masks, so no script runs, and under reduced
    # motion the button rests with its label fully shown.
    #
    # Adapted from Magic UI's shiny-button (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original springs a
    # motion value in React; here the spring is a keyframe with an
    # ease-out curve and the one-second rest the original repeats with.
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
        "A form submit passes type: :submit. Colours follow the theme's primary and foreground tokens."
      ].freeze

      option :type, :symbol, default: :button, doc: "The native button type."
      option :disabled, :boolean, default: false, doc: "Disables the button natively."

      validates :type, inclusion: { in: TYPES }

      part "magicui-shiny-button", "The button; it runs the sweep and the pop-in"
      part "magicui-shiny-button-label", "The uppercase label, masked by the sweep"
      part "magicui-shiny-button-outline", "The decorative one-pixel outline the sweep brightens"

      # The root: a <button> with its type.
      def root_attributes
        super("type" => type, "disabled" => (disabled || nil))
      end
    end
  end
end
