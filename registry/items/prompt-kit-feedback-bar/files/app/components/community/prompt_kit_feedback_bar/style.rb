# frozen_string_literal: true

module Community
  module PromptKitFeedbackBar
    # Style dictionary for the feedback bar: one bordered row as wide as
    # its content, inline like the original, so two bars sit side by side;
    # the actions muted until hovered.
    class Style < Poetry::Core::Style
      base "inline-flex items-center rounded-xl border bg-background text-sm"

      element :title, "flex flex-1 items-center gap-4 py-3 pl-4"
      element :question, "font-medium text-foreground"
      element :rating, "flex items-center gap-0.5 px-3 text-muted-foreground"
      # 44 px square round the button, as the original's p-3 round its
      # 20 px glyph, so the divider is that tall and stops short of a
      # taller bar's border.
      element :dismiss, "flex items-center border-l p-1.5 text-muted-foreground"
      element :close_icon, "size-5"
    end
  end
end
