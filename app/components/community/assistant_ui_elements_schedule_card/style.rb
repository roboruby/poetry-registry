# frozen_string_literal: true

module Community
  module AssistantUiElementsScheduleCard
    # The original's card, tile, switch and run-row classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} group flex w-full max-w-sm flex-col gap-3 rounded-2xl p-4"

      element :header, "flex items-center gap-2.5"
      element :tile, "bg-foreground/[0.05] text-muted-foreground flex size-7 shrink-0 items-center justify-center rounded-lg"
      element :clock, "size-3.5 shrink-0"
      element :titles, "flex min-w-0 flex-1 flex-col"
      element :name, "truncate text-[13.5px] font-medium"
      element :muted, "text-muted-foreground"
      element :form, "contents"
      element :switch, "bg-foreground/15 aria-checked:bg-foreground/80 flex h-5 w-9 shrink-0 items-center rounded-full p-0.5 transition-colors duration-200"
      element :thumb, "bg-background size-4 rounded-full transition-transform duration-200 motion-reduce:transition-none group-data-[enabled=true]:translate-x-4"
      element :next, "flex items-baseline gap-2 rounded-xl px-3 py-2 group-data-[enabled=false]:opacity-45"
      element :next_value, "text-foreground/80 text-[13px] group-data-[enabled=false]:hidden"
      element :paused, "text-foreground/80 hidden text-[13px] group-data-[enabled=false]:inline"
      element :history, "flex flex-col gap-1"
      element :run, "flex items-baseline gap-2"
      element :ok, "text-success size-3 shrink-0 translate-y-0.5"
      element :failed, "text-destructive size-3 shrink-0 translate-y-0.5"
      element :run_at, "text-foreground/60 min-w-0 flex-1 truncate text-xs"
      element :run_status, "text-muted-foreground shrink-0"
    end
  end
end
