# frozen_string_literal: true

module Community
  module MagicuiWordRotate
    # A heading whose word turns over into the next in place. The words are
    # server-rendered and stacked in one cell by poetry_word_rotate, so the
    # first shows before any script runs and the line never reflows.
    #
    # Adapted from magicui/word-rotate (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original swaps one h1
    # through motion's AnimatePresence; this composes poetry-motion's word
    # rotate, which slides the words with CSS.
    #
    # @example
    #   <%= magicui_word_rotate(words: %w[Word Rotate], class: "text-4xl font-bold") %>
    class Component < Poetry::Core::Component
      helper :magicui_word_rotate

      AGENT_RULES = [
        "The first word is what renders and what a screen reader hears; order the words so the page reads right with only it.",
        "It rotates forever, so use it as decoration on a heading, never for content a reader must catch."
      ].freeze

      option :words, :list, required: true, doc: "The words, the first one first (at least two)."
      option :duration, :integer, default: 2500, doc: "Milliseconds each word shows."
      option :heading_class, :string, default: "", doc: "Classes for the heading, e.g. its size and weight."

      part "magicui-word-rotate", "The clipped wrapper"
      part "magicui-word-rotate-heading", "The heading holding the rotating word"

      def rotating_words
        render Poetry::Motion::WordRotate::Component.new(words: words, interval: duration, rounds: 0)
      end
    end
  end
end
