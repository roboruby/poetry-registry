# frozen_string_literal: true

module Community
  module AssistantUiElementsCodeRunner
    # The original's classes over the shared surfaces; red-600 is the
    # theme's destructive token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex w-full max-w-md flex-col overflow-hidden rounded-2xl"

      element :header, "flex items-center gap-2 px-3.5 py-2"
      element :language, "#{S::MONO} text-muted-foreground min-w-0 flex-1"
      element :duration, "#{S::MONO} text-muted-foreground shrink-0 tabular-nums"
      element :run, "#{S::GHOST_BUTTON} size-7 shrink-0 disabled:pointer-events-none"
      element :play, "size-3.5 translate-x-px"
      element :spinner, "size-3.5 animate-spin motion-reduce:animate-none"
      element :code, "border-foreground/[0.07] overflow-x-auto border-t px-3.5 py-2.5 font-mono text-xs leading-relaxed"
      element :code_text, "text-foreground/75"
      element :output, "border-foreground/[0.07] community-assistant-ui-elements-code-runner-output flex flex-col border-t px-3.5 py-2.5"
      element :output_label, "#{S::MONO} text-muted-foreground pb-1"
      element :scroll, S::CODE_SCROLL
      element :surface, "#{S::CODE_SURFACE} flex flex-col"
      element :line, "community-assistant-ui-elements-code-runner-line font-mono text-xs leading-relaxed whitespace-pre text-foreground/70"
      element :line_error, "community-assistant-ui-elements-code-runner-line font-mono text-xs leading-relaxed whitespace-pre text-destructive"
      element :caret, "bg-foreground/40 h-[1em] w-[2px] animate-pulse rounded-full motion-reduce:animate-none"
    end
  end
end
