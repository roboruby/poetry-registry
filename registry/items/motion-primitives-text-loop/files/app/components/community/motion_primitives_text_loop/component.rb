# frozen_string_literal: true

module Community
  module MotionPrimitivesTextLoop
    # A line of text that swaps through a list of phrases in place. The
    # items are server-rendered and stacked in one cell by poetry_word_rotate,
    # so the first shows before any script runs and the line never reflows.
    #
    # Adapted from motion-primitives/text-loop (MIT, Copyright (c) 2024
    # ibelick), https://github.com/ibelick/motion-primitives. The original
    # swaps one child through motion's AnimatePresence; this composes
    # poetry-motion's word rotate, which slides the items with CSS.
    #
    # @example
    #   <%= motion_primitives_text_loop(items: ["Fast", "Simple"], class: "font-medium") %>
    class Component < Poetry::Core::Component
      helper :motion_primitives_text_loop

      AGENT_RULES = [
        "The first item is what renders and what a screen reader hears; order the items so the page reads right with only it.",
        "It loops forever, so use it as decoration, never for content a reader must catch."
      ].freeze

      option :items, :list, required: true, doc: "The phrases, the first one first (at least two)."
      option :interval, :float, default: 2, doc: "Seconds each phrase shows."

      part "motion-primitives-text-loop", "The inline wrapper"

      def rotating_items
        render Poetry::Motion::WordRotate::Component.new(words: items, interval: (interval * 1000).round, rounds: 0)
      end
    end
  end
end
