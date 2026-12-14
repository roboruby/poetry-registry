# frozen_string_literal: true

module Community
  module KiboUiKanban
    # The original's board: equal columns 16px apart, each a muted panel
    # with a border, a small shadow and a 2px ring that shows in the primary
    # colour while it is the nearest target, its header ruled off from its
    # cards. A card is Poetry's Card at the original's 12px padding and
    # medium corner. The root takes back 4px of padding with a negative
    # margin so the rings and shadows stay in view when it scrolls sideways.
    class Style < Poetry::Core::Style
      base "-m-1 block min-w-0 overflow-x-auto p-1 data-[dragging]:cursor-grabbing"

      element :grid, "grid size-full grid-flow-col auto-cols-[minmax(var(--kibo-ui-kanban-column-min,12rem),1fr)] gap-4"
      element :board, "flex size-full min-h-40 flex-col divide-y overflow-hidden rounded-md border bg-secondary " \
                      "text-xs shadow-sm ring-2 ring-transparent transition-all data-[over]:ring-primary"
      element :header, "m-0 p-2 text-sm font-semibold"
      element :scroll, "overflow-hidden"
      element :cards, "flex grow flex-col gap-2 p-2"
      element :item, "group/kibo-ui-kanban-item rounded-md outline-none select-none touch-pan-y " \
                     "focus-visible:ring-[3px] focus-visible:ring-ring/50 data-[ghost]:pointer-events-none " \
                     "data-[ghost]:opacity-30 data-[overlay]:pointer-events-none data-[overlay]:fixed " \
                     "data-[overlay]:z-[999] data-[overlay]:m-0 data-[settling]:opacity-0"
      element :card, "cursor-grab gap-4 rounded-md p-3 shadow-sm " \
                     "group-data-[lifted]/kibo-ui-kanban-item:cursor-grabbing " \
                     "group-data-[lifted]/kibo-ui-kanban-item:ring-2 group-data-[lifted]/kibo-ui-kanban-item:ring-primary"
      element :content, "flex flex-col gap-4 px-0"
      element :name, "m-0 text-sm font-medium"
      element :instructions, "hidden"
    end
  end
end
