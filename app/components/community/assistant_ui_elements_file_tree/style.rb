# frozen_string_literal: true

module Community
  module AssistantUiElementsFileTree
    # Style dictionary: the paper card, header and indented rows.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "#{SURFACES::PAPER} flex w-full max-w-sm min-w-0 flex-col gap-2 rounded-2xl p-3.5"

      element :header, "flex items-baseline justify-between px-1"
      element :count, "text-[13.5px] font-medium"
      element :totals, "#{SURFACES::MONO} tabular-nums"
      element :list, "flex flex-col"
      element :row, "flex items-center gap-2 rounded-lg px-1 py-1 text-[13px] transition-colors duration-300 hover:bg-foreground/[0.03] animate-[community-assistant-ui-elements-file-tree-in_300ms_both] motion-reduce:animate-none"
      element :chevron, "size-3 shrink-0 text-muted-foreground"
      element :folder_icon, "size-3.5 shrink-0 text-muted-foreground"
      element :file_icon, "ms-3 size-3.5 shrink-0 text-muted-foreground"
      element :folder_name, "min-w-0 flex-1 truncate text-foreground/60"
      element :file_name, "min-w-0 flex-1 truncate text-foreground/85"
      element :counts, "#{SURFACES::MONO} shrink-0 tabular-nums"
    end
  end
end
