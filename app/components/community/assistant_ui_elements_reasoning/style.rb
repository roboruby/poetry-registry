# frozen_string_literal: true

module Community
  module AssistantUiElementsReasoning
    # The original's reasoningVariants (outline, ghost, muted), its trigger,
    # the panel with its fades and the max-h-64 scrolling text.
    class Style < Poetry::Core::Style
      base "mb-4 w-full"

      variant :variant, outline: "rounded-lg border px-3 py-2", ghost: "", muted: "rounded-lg bg-muted/50 px-3 py-2"

      element :collapsible, "w-full"
      element :trigger, "group/trigger flex max-w-[75%] origin-left items-center gap-2 py-1.5 text-sm text-muted-foreground " \
                        "transition-[color,scale] hover:text-foreground active:scale-[0.98] focus-visible:outline-none " \
                        "focus-visible:ring-2 focus-visible:ring-ring rounded-sm"
      element :icon, "size-4 shrink-0"
      element :label, "inline-block leading-none tabular-nums"
      element :chevron, "mt-0.5 size-4 shrink-0 -rotate-90 transition-transform duration-200 ease-[cubic-bezier(0.32,0.72,0,1)] " \
                        "motion-reduce:transition-none group-aria-expanded/trigger:rotate-0"
      element :content, "relative text-sm text-muted-foreground outline-none"
      element :fade_top, "community-assistant-ui-elements-reasoning-fade-top pointer-events-none absolute inset-x-0 top-0 z-10 h-8"
      element :fade_bottom, "community-assistant-ui-elements-reasoning-fade-bottom pointer-events-none absolute inset-x-0 bottom-0 z-10 h-8"
      element :text, "community-assistant-ui-elements-reasoning-text relative z-0 max-h-64 overflow-y-auto ps-6 pt-2 pb-2 leading-relaxed text-pretty"
      element :body, "space-y-4"
      element :part, "space-y-4"
      element :paragraph, ""
    end
  end
end
