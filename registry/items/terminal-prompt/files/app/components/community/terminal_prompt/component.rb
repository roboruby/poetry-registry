# frozen_string_literal: true

module Community
  module TerminalPrompt
    # A shell prompt and a blinking block cursor in the monospace font, as
    # a quiet loading indicator: a status announced by its label, the
    # prompt and cursor hidden from assistive technology, the blink a CSS
    # animation that holds still under reduced motion.
    #
    # Adapted from Amicro's mac-terminal (MIT, Copyright (c) 2026 Syed
    # Subhan Uddin), https://github.com/Subhan-code/Amicro--Micro-transitions-.
    # The original animates the cursor with a motion library; a keyframe
    # does the same here.
    #
    # @example While a command runs
    #   <%= community_terminal_prompt(label: "Deploying") %>
    class Component < Poetry::Core::Component
      helper :community_terminal_prompt

      AGENT_RULES = [
        "A loading indicator: label: says what is loading, for screen readers; the prompt and cursor are decoration.",
        "Remove it when the work finishes; it never carries the result."
      ].freeze

      option :prompt, :string, default: "~ %", doc: "The prompt text before the cursor."
      option :label, :string, default: "Loading", doc: "What a screen reader announces."

      part "terminal-prompt", "The status root in the monospace font"
      part "terminal-prompt-cursor", "The blinking block cursor"

      # The root: a polite status.
      def root_attributes
        super("role" => "status")
      end
    end
  end
end
