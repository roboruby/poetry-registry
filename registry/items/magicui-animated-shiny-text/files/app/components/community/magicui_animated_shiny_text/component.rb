# frozen_string_literal: true

module Community
  module MagicuiAnimatedShinyText
    # Text with a light glare that pans across it on a loop, as if it were
    # shimmering. Pure CSS: the glare is a clipped gradient whose position
    # a keyframe moves, and it holds still under reduced motion.
    #
    # Adapted from Magic UI's animated-shiny-text (MIT, Copyright (c) Magic
    # UI), https://github.com/magicuidesign/magicui.
    #
    # @example A shimmering announcement
    #   <%= magicui_animated_shiny_text { "Introducing Poetry" } %>
    class Component < Poetry::Core::Component
      helper :magicui_animated_shiny_text

      AGENT_RULES = [
        "Wrap short text only (a badge line, a heading); shimmer_width: is the glare's width in pixels.",
        "The text stays fully readable when motion is off."
      ].freeze

      option :shimmer_width, :integer, default: 100, doc: "Width of the glare in pixels."

      part "magicui-animated-shiny-text", "The shimmering span"

      def root_attributes
        super("style" => "--shiny-width: #{shimmer_width.to_i}px")
      end
    end
  end
end
