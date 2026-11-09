# frozen_string_literal: true

module Community
  module AssistantUiElementsSpeakerIdentity
    # The original's row, avatar tones and text classes.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-3.5"

      element :turn, "flex gap-2.5"
      element :avatar, "flex size-6 shrink-0 items-center justify-center"
      element :user, "bg-foreground/[0.06] text-muted-foreground rounded-lg"
      element :agent, "bg-chart-2/12 text-chart-2 rounded-lg"
      element :subagent, "bg-foreground/[0.06] text-muted-foreground rounded-full"
      element :tool, "bg-foreground/[0.04] text-muted-foreground rounded-lg"
      element :body, "flex min-w-0 flex-1 flex-col gap-0.5"
      element :heading, "flex items-baseline gap-1.5"
      element :name, "text-[13px] font-medium"
      element :text, "text-foreground/65 text-[13.5px] leading-relaxed break-words"
    end
  end
end
