# frozen_string_literal: true

module Community
  module AssistantUiElementsStreamingText
    # Style dictionary: the paragraph, the colour-transitioning word, its
    # fresh and monospace treatments, and the pulsing caret.
    class Style < Poetry::Core::Style
      base "min-h-[8.5rem] max-w-sm text-sm leading-relaxed text-pretty"

      element :word, ""
      element :word_inner, "transition-colors duration-700 motion-reduce:transition-none"
      element :fresh, "text-chart-2"
      element :mono, "bg-foreground/[0.06] rounded-md px-1.5 py-0.5 font-mono text-[0.85em]"
      element :caret, "-mb-0.5 ml-0.5 inline-block h-4 w-0.5 animate-pulse rounded-full bg-chart-2 motion-reduce:animate-none"
    end
  end
end
