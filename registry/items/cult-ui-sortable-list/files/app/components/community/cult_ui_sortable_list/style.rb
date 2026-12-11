# frozen_string_literal: true

module Community
  module CultUiSortableList
    # The sortable list's layout and type: the original's row, checkbox,
    # number and title geometry on the item's own dark colours (custom
    # properties the item's stylesheet sets), Poetry's ghost buttons with
    # their hover tint taken off, and the pod and seam placed beside a
    # checked row. The root carries the dark scheme, so Poetry's parts in a
    # row read as they do on a dark page. The checked look, the open look,
    # the shadows and the motion are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "cult-ui-sortable-list dark block w-full min-w-0"

      element :list, "relative m-0 flex list-none flex-col p-0 outline-none"
      element :item, "relative my-2 flex items-center outline-none select-none"
      element :row, "relative z-[1] min-w-0 flex-1 cursor-grab overflow-hidden rounded-xl bg-(--cult-ui-sortable-list-row)"
      element :body, "flex items-center justify-center"
      element :lead, "flex items-center gap-2"
      element :check, "flex shrink-0 ps-3 pt-1"
      element :checkbox, "size-5 rounded-md border-(--cult-ui-sortable-list-check-border) " \
                         "bg-(--cult-ui-sortable-list-check-fill) data-checked:bg-(--cult-ui-sortable-list-check-on) " \
                         "data-checked:text-(--cult-ui-sortable-list-check-mark)"
      element :number, "m-0 ps-1 font-mono text-xs text-(--cult-ui-sortable-list-number)"
      element :heading, "relative grid min-w-[130px] px-1 sm:min-w-[150px]"
      element :title, "[grid-area:1/1] text-base tracking-tighter text-(--cult-ui-sortable-list-ink) md:text-lg"
      element :delete, "[grid-area:1/1] text-base tracking-tighter text-(--cult-ui-sortable-list-danger) md:text-lg"
      element :extra, "flex h-full w-full flex-col items-center justify-center gap-2 py-3"
      element :open, "relative z-10 -my-1.5 ms-auto me-1.5 size-8 text-(--cult-ui-sortable-list-icon) " \
                     "hover:bg-transparent hover:text-(--cult-ui-sortable-list-icon) dark:hover:bg-transparent"
      element :open_icon, "size-5 stroke-1"
      element :panel, "flex w-full flex-col"
      element :content, "flex w-full min-w-0 flex-col"
      element :close, "absolute end-1.5 top-1.5 z-10 size-8 text-(--cult-ui-sortable-list-close) " \
                      "hover:bg-transparent hover:text-(--cult-ui-sortable-list-close) dark:hover:bg-transparent"
      element :close_icon, "size-5"
      element :connector, "absolute inset-y-0 end-[42px] my-auto h-6 w-3 border-y border-(--cult-ui-sortable-list-seam) " \
                          "bg-(--cult-ui-sortable-list-pod)"
      element :pod, "absolute inset-y-0 end-0 my-auto h-10 rounded-s-sm rounded-e-xl border-e-2 " \
                    "border-(--cult-ui-sortable-list-danger-edge) bg-(--cult-ui-sortable-list-pod-fill)"
      element :remove, "size-10 rounded-md hover:bg-transparent"
      element :remove_icon, "size-4 fill-(--cult-ui-sortable-list-danger-fill) text-(--cult-ui-sortable-list-danger)"
      element :hint, "hidden"
      element :live, "sr-only"
      element :blank, ""
    end
  end
end
