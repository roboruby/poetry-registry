# frozen_string_literal: true

module Community
  # The pieces a math step's expression is built from: a stacked fraction, a
  # superscript and a subscript (the original's Frac, Sup and Sub). Each takes
  # a String, a safe buffer, another piece or an Array of them, escapes every
  # plain String, and returns an html_safe buffer, so pieces nest (a sup
  # inside a frac's over) and never trust a caller's text. Singleton methods
  # only, so Rails's `helper :all` adds no bare `frac` to views: call them by
  # full name.
  #
  #   math = Community::AssistantUiElementsMathBlockHelper
  #   math.frac(over: ["−3 ± √(3", math.sup("2"), " + 16)"], under: "4")
  #
  # Adapted from @assistant-ui/elements-math-block (MIT, Copyright (c) 2026
  # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
  module AssistantUiElementsMathBlockHelper
    extend ActionView::Helpers::TagHelper
    extend ActionView::Helpers::OutputSafetyHelper

    SLOT = "assistant-ui-elements-math-block"
    FRAC = "inline-flex flex-col items-center align-middle text-[0.85em] leading-tight"
    FRAC_OVER = "px-1"
    FRAC_UNDER = "border-foreground/40 w-full border-t px-1"
    SCRIPT = "text-[0.65em] not-italic"

    # A fraction: `over` stacked on `under` with a rule between.
    def self.frac(over:, under:)
      content_tag(:span, class: FRAC, data: { slot: "#{SLOT}-frac" }) do
        safe_join([
          content_tag(:span, join(over), class: FRAC_OVER, data: { slot: "#{SLOT}-frac-over" }),
          content_tag(:span, join(under), class: FRAC_UNDER, data: { slot: "#{SLOT}-frac-under" })
        ])
      end
    end

    # A superscript (an exponent).
    def self.sup(text)
      content_tag(:sup, join(text), class: SCRIPT)
    end

    # A subscript (an index).
    def self.sub(text)
      content_tag(:sub, join(text), class: SCRIPT)
    end

    # Any expression value as one safe buffer: an Array is joined with no
    # separator, plain Strings escaped, safe buffers kept.
    def self.join(value)
      safe_join(Array(value))
    end
  end
end
