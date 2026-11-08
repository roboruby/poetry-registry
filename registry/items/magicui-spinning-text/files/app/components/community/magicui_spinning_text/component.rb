# frozen_string_literal: true

module Community
  module MagicuiSpinningText
    # Text laid out letter by letter around a circle, the whole ring turning
    # forever. The letters are decoration (hidden from assistive technology)
    # and a screen-reader-only copy carries the text. The turn is a CSS
    # keyframe on the ring, so it needs no script and stops under reduced
    # motion.
    #
    # Adapted from Magic UI's spinning-text (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original turns the ring
    # with a motion library; a keyframe does the same here.
    #
    # @example A badge ring
    #   <%= magicui_spinning_text(text: "learn more • read the docs • ", class: "size-40") %>
    class Component < Poetry::Core::Component
      helper :magicui_spinning_text

      AGENT_RULES = [
        "text: is one string; a trailing space is added so the ring closes. Put a separator like a bullet at the end for a clean seam.",
        "The ring has no size of its own: give it a width and height with class:, and the radius in ch units sets how far the letters sit from the centre."
      ].freeze

      option :text, :string, doc: "The text set around the circle."
      option :duration, :integer, default: 10, doc: "Seconds per full turn."
      option :reverse, :boolean, default: false, doc: "Turn counter-clockwise."
      option :radius, :integer, default: 5, doc: "Distance of the letters from the centre, in ch units."

      part "magicui-spinning-text", "The turning ring"
      part "magicui-spinning-text-letter", "One letter, placed on the circle"

      def root_attributes
        super("style" => "--spin-duration: #{duration}s; --spin-to: #{reverse ? -360 : 360}deg;")
      end

      private

      # The text's letters plus the closing space, as in the original.
      def letters = (text.to_s.chars + [ " " ])

      def letter_style(index)
        "--index: #{index}; --total: #{letters.size}; --radius: #{radius};"
      end
    end
  end
end
