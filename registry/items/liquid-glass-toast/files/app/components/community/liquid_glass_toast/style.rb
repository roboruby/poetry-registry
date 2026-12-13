# frozen_string_literal: true

module Community
  module LiquidGlassToast
    # Style dictionary for the glass toaster, laid over Poetry's toaster:
    # a block box with no padding, gap or width cap of its own (the item's
    # stylesheet places it, sizes it and stacks the toasts in it). The
    # header is a row 44 px tall over the list, its frost reaching 40 px
    # past its sides, 50 px above it and 40 px below; its name is 15 px
    # semibold and cut short where it does not fit. A header button's face
    # is its word and its icon laid one over the other.
    class Style < Poetry::Core::Style
      base "group/liquid-glass-toast block max-w-none gap-0 overflow-visible p-0"

      element :head, "absolute inset-x-0 h-11"
      element :haze, "pointer-events-none absolute -top-[50px] -bottom-[40px] -inset-x-10"
      element :haze_layer, "absolute inset-0"
      element :row, "relative flex h-full items-center gap-2 pr-1.5 pl-4"
      element :title, "min-w-0 flex-1 truncate font-semibold text-[15px]"
      element :reveal, "relative grid items-center overflow-hidden"
      element :word, "col-start-1 row-start-1 block"
      element :word_text, "block w-max whitespace-nowrap"
      element :mark, "col-start-1 row-start-1 flex w-max items-center justify-self-start " \
                     "[&_svg]:size-3 [&_svg]:stroke-[2.5px]"
    end
  end
end
