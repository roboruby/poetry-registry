# frozen_string_literal: true

module Community
  module MotionPrimitivesSpinningText
    # Text set letter by letter around a circle, the whole ring turning at a
    # steady pace. Each letter is hidden from assistive technology and the
    # text is read once from a screen-reader-only copy.
    #
    # Adapted from motion-primitives' spinning-text (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # turns the ring with a motion library; a CSS keyframe does it here, and
    # the letters are placed server-side with the same CSS variables.
    #
    # @example A badge ring
    #   <%= motion_primitives_spinning_text(text: "Poetry * Ruby * Rails * ", class: "size-40") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_spinning_text

      AGENT_RULES = [
        "text: is the whole string; it is split into letters placed on a circle. End it with a separator so the ring closes.",
        "Give the element a size with a class; the ring is centered in it. radius: is in ch and font_size: in rem."
      ].freeze

      option :text, :string, default: "", doc: "The text to set around the circle."
      option :duration, :float, default: 10, doc: "Seconds per full turn."
      option :reverse, :boolean, default: false, doc: "Turn counter-clockwise."
      option :font_size, :float, default: 1, doc: "Letter size in rem."
      option :radius, :float, default: 5, doc: "Circle radius in ch."

      part "motion-primitives-spinning-text", "The turning ring"
      part "motion-primitives-spinning-text-letter", "One letter on the circle"

      def letters = text.to_s.chars

      # The letter's place on the circle, as the original computes it.
      def letter_style(index)
        "--index:#{index};--total:#{letters.size};--font-size:#{font_size};--radius:#{radius};" \
          "font-size:calc(var(--font-size, 2) * 1rem);" \
          "transform:translate(-50%, -50%) rotate(calc(360deg / var(--total) * var(--index))) translateY(calc(var(--radius, 5) * -1ch));" \
          "transform-origin:center"
      end

      def root_attributes
        super("style" => "animation-duration:#{duration}s;#{reverse ? 'animation-direction:reverse' : ''}")
      end
    end
  end
end
