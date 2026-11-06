# frozen_string_literal: true

module Community
  module PromptKitFeedbackBar
    # Style dictionary for the feedback bar: one bordered row, the question
    # filling the space, the actions muted until hovered.
    class Style < Poetry::Core::Style
      base "inline-flex w-full items-stretch rounded-xl border bg-background text-sm"

      element :title, "flex flex-1 items-center gap-4 py-3 pl-4"
      element :question, "font-medium text-foreground"
      element :rating, "flex items-center gap-0.5 px-3 text-muted-foreground"
      element :dismiss, "flex items-center border-l px-1.5 text-muted-foreground"
    end
  end
end
