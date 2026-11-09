# frozen_string_literal: true

module Community
  module AssistantUiElementsTaskCard
    # The original's classes on the shared paper surface and mono text; the
    # chevron turns from the trigger's aria-expanded.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "#{SURFACES::PAPER} flex w-full max-w-sm flex-col overflow-hidden rounded-2xl"

      element :trigger, "group/trigger flex items-center gap-2.5 px-3.5 py-2.5 text-start transition-colors " \
                        "hover:enabled:bg-foreground/[0.03] disabled:cursor-default"
      element :label, "min-w-0 flex-1 truncate text-[13.5px]"
      element :meta, "#{SURFACES::MONO} max-w-24 shrink-0 truncate text-muted-foreground"
      element :elapsed, "#{SURFACES::MONO} shrink-0 tabular-nums text-muted-foreground"
      element :chevron, "size-3 shrink-0 text-muted-foreground transition-transform duration-200 " \
                        "motion-reduce:transition-none group-aria-expanded/trigger:rotate-90"
      element :actions, "border-t border-border/60 px-3.5 py-2.5"
      element :transcript, "flex flex-col gap-2 border-t border-border/60 px-3.5 py-2.5"
      element :result, "border-t border-border/60 px-3.5 py-2 text-xs leading-relaxed text-foreground/70"
    end
  end
end
