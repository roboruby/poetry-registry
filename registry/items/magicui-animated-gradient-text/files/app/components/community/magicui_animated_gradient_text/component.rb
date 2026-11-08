# frozen_string_literal: true

module Community
  module MagicuiAnimatedGradientText
    # Inline text filled with a gradient that slides between two colors
    # and back, so a word or phrase shimmers inside a sentence or badge.
    # The gradient is a clipped background; the text stays real text.
    #
    # Adapted from Magic UI's animated-gradient-text (MIT, Copyright (c)
    # Magic UI), https://github.com/magicuidesign/magicui. The original's
    # orange and purple become the theme's chart ramp (chart-1 to chart-4,
    # two tones that never coincide, where primary and accent-foreground
    # are one color in the default theme); the two options take any CSS
    # color, the original's hex included.
    #
    # @example A highlighted phrase
    #   <%= magicui_animated_gradient_text { "Introducing Poetry" } %>
    class Component < Poetry::Core::Component
      helper :magicui_animated_gradient_text

      AGENT_RULES = [
        "Wrap a short phrase; the gradient is the text fill, so keep it to a few words.",
        "color_from: and color_to: take any CSS color and default to the theme's chart-1 and chart-4; pick two that differ in every theme. speed: higher is faster (the gradient also widens)."
      ].freeze

      option :speed, :float, default: 1.0, doc: "Scales the background size; higher slides faster."
      option :color_from, :string, default: "var(--chart-1)", doc: "The gradient's start and end color, any CSS color."
      option :color_to, :string, default: "var(--chart-4)", doc: "The gradient's middle color, any CSS color."

      part "magicui-animated-gradient-text", "The inline text span with the sliding gradient fill"

      def root_attributes
        super("style" => "--bg-size: #{(speed.to_f * 300).round(2).to_s.sub(/\.0\z/, "")}%; --color-from: #{color_from}; --color-to: #{color_to}")
      end
    end
  end
end
