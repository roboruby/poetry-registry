# frozen_string_literal: true

module Community
  module AssistantUiElementsModelPicker
    # The original's picker, family, row, chip and column classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-1 rounded-2xl p-2"

      element :family, "flex flex-col"
      element :family_label, "text-muted-foreground px-2 pt-2 pb-1"
      element :form, "contents"
      element :row, "group flex items-center gap-2.5 rounded-xl px-2 py-2 text-start transition-colors " \
                    "aria-pressed:bg-foreground/[0.06] aria-[current=true]:bg-foreground/[0.06]"
      element :row_interactive, "w-full not-aria-pressed:hover:bg-foreground/[0.035]"
      element :check_box, "flex size-3.5 shrink-0 items-center justify-center"
      element :check, "community-assistant-ui-elements-model-picker-check text-foreground/70 size-3.5 shrink-0 opacity-0"
      element :middle, "flex min-w-0 flex-1 flex-col gap-1"
      element :name, "truncate text-[13.5px]"
      element :capabilities, "flex flex-wrap gap-1"
      element :capability, "text-muted-foreground rounded px-1 py-px"
      element :right, "flex shrink-0 flex-col items-end gap-1"
      element :meta, "text-muted-foreground tabular-nums"
    end
  end
end
