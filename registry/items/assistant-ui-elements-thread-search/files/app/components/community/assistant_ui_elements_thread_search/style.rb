# frozen_string_literal: true

module Community
  module AssistantUiElementsThreadSearch
    # Style dictionary: the paper card (PAPER from elements-surfaces), the
    # field row, the input, the listbox and its groups, the rows (the
    # active one tinted; a selectable row also tints on hover) and the
    # no-match status. Every class is the original's.
    class Style < Poetry::Core::Style
      surfaces = Community::AssistantUiElementsSurfacesHelper

      base "#{surfaces::PAPER} flex w-full max-w-sm flex-col gap-1.5 rounded-2xl p-3"

      element :form, "hidden"
      element :field, "#{surfaces::FIELD} flex items-center gap-2 rounded-xl px-2.5 py-1.5"
      element :search_icon, "text-muted-foreground size-3.5 shrink-0"
      element :input, "text-foreground/85 placeholder:text-muted-foreground min-w-0 flex-1 bg-transparent text-[13px] outline-none"
      element :list, "flex flex-col gap-1.5"
      element :group, "flex flex-col"
      element :group_label, "#{surfaces::MONO} text-muted-foreground px-2 pb-1"
      element :option, "flex flex-col gap-0.5 rounded-xl px-2 py-1 text-start transition-colors " \
                       "aria-selected:bg-foreground/[0.05]"
      element :option_button, "flex flex-col gap-0.5 rounded-xl px-2 py-1 text-start transition-colors " \
                              "aria-selected:bg-foreground/[0.05] not-aria-selected:hover:bg-foreground/[0.03]"
      element :title_row, "flex items-center gap-1.5"
      element :pin, "text-muted-foreground size-2.5 shrink-0"
      element :title, "min-w-0 flex-1 truncate text-[13px]"
      element :preview, "text-muted-foreground truncate text-xs"
      element :empty, "text-muted-foreground px-2 py-4 text-center text-xs"
      element :query, ""
    end
  end
end
