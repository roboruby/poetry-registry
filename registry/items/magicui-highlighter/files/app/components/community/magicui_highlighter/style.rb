# frozen_string_literal: true

module Community
  module MagicuiHighlighter
    # Style dictionary for the highlighter: an inline-block that isolates
    # its stacking, the stretched SVG over the text (or behind it for a
    # highlight), and each stroke drawing in with a dash animation timed by
    # its custom properties, still under reduced motion and hidden while
    # the in_view controller holds it. Each class stays one literal, so
    # Tailwind's scan finds it whole.
    class Style < Poetry::Core::Style
      DRAW = "animate-[community-magicui-highlighter-draw_var(--magicui-highlighter-duration)_ease-out_var(--magicui-highlighter-delay)_backwards]" # rubocop:disable Layout/LineLength

      base "group/magicui-highlighter relative isolate inline-block bg-transparent"

      element :behind, "pointer-events-none absolute -z-10 overflow-visible group-data-hidden/magicui-highlighter:invisible"
      element :over, "pointer-events-none absolute overflow-visible group-data-hidden/magicui-highlighter:invisible"
      element :stroke, "stroke-(--magicui-highlighter-color) #{DRAW} motion-reduce:animate-none " \
                       "group-data-hidden/magicui-highlighter:animate-none"
    end
  end
end
