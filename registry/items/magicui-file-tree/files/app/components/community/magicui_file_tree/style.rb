# frozen_string_literal: true

module Community
  module MagicuiFileTree
    # Style dictionary for the file tree: compact rows that fit their
    # text, the selected row on the muted surface, a one-pixel guide line
    # down each open folder, the folder panel's height animation, and the
    # collapse button in the bottom corner, where the original puts it.
    class Style < Poetry::Core::Style
      base "relative size-full text-sm"

      element :scroller, "relative h-full overflow-auto px-2"
      element :list, "flex flex-col gap-1"
      element :folder, "relative h-full overflow-hidden"
      element :folder_row, "group/folder flex items-center gap-1 rounded-md text-sm outline-none " \
                           "focus-visible:ring-[3px] focus-visible:ring-ring/50 cursor-pointer " \
                           "data-selected:bg-muted disabled:cursor-not-allowed disabled:opacity-50"
      element :file_row, "flex w-fit items-center gap-1 rounded-md pr-1 text-sm outline-none duration-200 ease-in-out " \
                         "focus-visible:ring-[3px] focus-visible:ring-ring/50 rtl:pr-0 rtl:pl-1 cursor-pointer " \
                         "data-selected:bg-muted disabled:cursor-not-allowed disabled:opacity-50"
      element :icon, "size-4 shrink-0"
      element :closed_icon, "size-4 shrink-0 group-aria-expanded/folder:hidden"
      element :open_icon, "hidden size-4 shrink-0 group-aria-expanded/folder:block"
      element :panel, "relative h-(--collapsible-panel-height) overflow-hidden text-sm transition-[height] duration-200 ease-out " \
                      "data-starting-style:h-0 data-ending-style:h-0 motion-reduce:transition-none"
      element :indicator, "absolute left-1.5 h-full w-px rounded-md bg-muted py-3 duration-300 ease-in-out hover:bg-border " \
                          "rtl:right-1.5 rtl:left-auto"
      element :collapse_button, "absolute right-2 bottom-1 h-8 w-fit p-1"
      element :children, "ml-5 flex flex-col gap-1 py-1 rtl:mr-5 rtl:ml-0"
    end
  end
end
