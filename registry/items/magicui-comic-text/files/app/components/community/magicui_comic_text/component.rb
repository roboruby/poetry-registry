# frozen_string_literal: true

module Community
  module MagicuiComicText
    # Comic-book lettering: upright uppercase text with a thick outline, a
    # halftone dot fill and a hard double shadow, that pops in with an
    # overshoot. The text is the block content; the end state is in the HTML
    # and a CSS keyframe plays the entrance (still under reduced motion).
    #
    # Adapted from Magic UI's comic-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui.
    #
    # @example
    #   <%= magicui_comic_text(font_size: 6) { "Boom!" } %>
    class Component < Poetry::Core::Component
      helper :magicui_comic_text

      AGENT_RULES = [
        "The text is the block content; keep it to a few words. font_size: is in rem and also scales the outline.",
        "Colours take any CSS colour; the fill defaults to the original's yellow, the dots and outline to theme tokens."
      ].freeze

      option :font_size, :float, default: 5, doc: "The type size in rem; the outline scales with it."
      option :dot_color, :string, default: "var(--destructive)", doc: "Any CSS colour, for the halftone dots and the inner shadow."
      option :fill_color, :string, default: "#facc15", doc: "Any CSS colour, behind the dots; the original's comic yellow by default."
      option :outline_color, :string, default: "var(--foreground)", doc: "Any CSS colour, for the outline and the outer shadow."

      part "magicui-comic-text", "The lettering"

      private

      def inline_style
        size = font_size.to_f
        [
          "font-size: #{size}rem", "font-family: 'Bangers', 'Comic Sans MS', 'Impact', sans-serif", "font-weight: 900",
          "-webkit-text-stroke: #{(size * 0.35).round(3)}px #{outline_color}",
          "filter: drop-shadow(5px 5px 0 #{outline_color}) drop-shadow(3px 3px 0 #{dot_color})",
          "background-color: #{fill_color}",
          "background-image: radial-gradient(circle at 1px 1px, #{dot_color} 1px, transparent 0)"
        ].join("; ")
      end
    end
  end
end
