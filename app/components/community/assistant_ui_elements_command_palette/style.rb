# frozen_string_literal: true

module Community
  module AssistantUiElementsCommandPalette
    # Style dictionary: the floating 20px card (FLOATING joins it from
    # elements-surfaces), the bare Command inside it, the rounded rows with
    # the original's soft highlight, and the chips. The parts Command gives
    # no class seam (the input row, the list, the headings, the empty
    # message) are restyled in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "assistant-ui-elements-command-palette flex w-full max-w-sm flex-col overflow-hidden rounded-[20px]"

      element :form, "hidden"

      element :command, "rounded-none bg-transparent text-inherit"

      element :item, "gap-2 rounded-xl px-2 py-1.5 text-start text-inherit transition-colors " \
                     "data-[highlighted]:bg-foreground/[0.06] data-[highlighted]:text-inherit"

      element :item_runnable, "gap-2 rounded-xl px-2 py-1.5 text-start text-inherit transition-colors " \
                              "data-[highlighted]:bg-foreground/[0.06] data-[highlighted]:text-inherit " \
                              "hover:not-data-[highlighted]:bg-foreground/[0.03]"

      element :label, "min-w-0 flex-1 truncate text-[13px]"

      # Command's shortcut slot sets text-xs; text-sm gives the chips the
      # row's line height back.
      element :keys, "flex shrink-0 gap-1 text-sm"

      element :chip, "text-muted-foreground rounded px-1.5 py-0.5"

      element :query, ""
    end
  end
end
