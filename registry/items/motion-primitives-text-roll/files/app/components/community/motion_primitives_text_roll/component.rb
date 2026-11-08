# frozen_string_literal: true

module Community
  module MotionPrimitivesTextRoll
    # Text that rolls once on load: each letter turns away on its X axis
    # while a copy of the same letter turns in beneath it, letter by
    # letter. The server renders the finished word; CSS keyframes with a
    # per-letter delay do the roll, and reduced motion keeps the word.
    #
    # Adapted from motion-primitives' text-roll (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The
    # original drives two motion spans per letter; keyframes do the same.
    #
    # @example
    #   <%= motion_primitives_text_roll(text: "Hello world") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_roll

      AGENT_RULES = [
        "Decorative headline text: the full text is also given to screen readers once, the letters are hidden from them.",
        "It rolls once on load; for a roll on hover or repeat, change the markup rather than this component."
      ].freeze

      option :text, :string, default: "Text roll", doc: "The text to roll."
      option :duration, :float, default: 0.5, doc: "Seconds each letter takes to turn."
      option :stagger, :float, default: 0.1, doc: "Seconds between one letter and the next."
      option :exit_delay, :float, default: 0.2, doc: "Extra seconds before the incoming letter starts turning."

      part "motion-primitives-text-roll", "The inline root"
      part "motion-primitives-text-roll-letter", "One letter's 3D stage"

      # Letters with their enter and exit delays, in seconds.
      def letters
        text.to_s.chars.each_with_index.map do |char, i|
          {
            char: (char == " " ? " " : char),
            style: "--tr-out:#{(i * stagger).round(3)}s;--tr-in:#{(i * stagger + exit_delay).round(3)}s;--tr-dur:#{duration}s"
          }
        end
      end
    end
  end
end
