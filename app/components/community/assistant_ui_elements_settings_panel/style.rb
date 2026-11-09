# frozen_string_literal: true

module Community
  module AssistantUiElementsSettingsPanel
    # The original's classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-4 rounded-[20px] p-4"

      element :group, "flex flex-col gap-1.5"
      element :label, "text-muted-foreground"
      element :models, "flex gap-0.5 rounded-full p-0.5"
      element :model, "flex-1 rounded-full py-1 text-xs font-medium transition-[background-color,color,scale] duration-150"
      element :model_pressable, "active:scale-[0.97] text-muted-foreground hover:text-foreground/70 aria-pressed:bg-background aria-pressed:text-foreground/90 aria-pressed:hover:text-foreground/90"
      element :model_static, "text-muted-foreground aria-[current=true]:bg-background aria-[current=true]:text-foreground/90"
      element :prompt, "text-foreground/80 focus-visible:ring-foreground/20 resize-none rounded-xl px-3 py-2 text-xs leading-relaxed outline-none focus-visible:ring-1"
      element :temperature_row, "flex items-baseline justify-between"
      element :readout, "text-muted-foreground tabular-nums"
      element :range, "accent-foreground/80 h-1 w-full"
      element :toggles, "flex flex-col gap-2.5"
      element :toggle, "flex items-center gap-3"
      element :copy, "flex min-w-0 flex-1 flex-col"
      element :toggle_label, "truncate text-[13px]"
      element :toggle_detail, "text-muted-foreground truncate text-xs"
      element :switch, "group flex h-5 w-9 shrink-0 items-center rounded-full p-0.5 bg-foreground/15 aria-checked:bg-foreground/80"
      element :switch_motion, "transition-colors duration-200"
      element :knob, "bg-background size-4 rounded-full group-aria-checked:translate-x-4"
      element :knob_motion, "transition-transform duration-200 motion-reduce:transition-none"
    end
  end
end
