# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorpicker
    # Style dictionary for the picker: an unboxed rounded-xs button (swatch,
    # then the label) in text-sm with the Tailwind focus ring (a 2px ring
    # outline 2px off, only on keyboard focus), and a popover panel sized to
    # its 14rem controls with a column of 8px gaps inside the Tailwind
    # dialog's 16px of padding.
    # The root is a block and the button a flex box, as the original's
    # button is, so no line box adds space under the swatch.
    class Style < Poetry::Core::Style
      base "block"

      element :button, "flex cursor-default items-center gap-2 rounded-xs border-0 bg-transparent p-0 font-sans text-sm text-foreground " \
                       "[-webkit-tap-highlight-color:transparent] outline-0 outline-offset-2 outline-ring " \
                       "focus-visible:outline-2 focus-visible:outline-solid forced-colors:outline-[Highlight]"
      element :popover, "community-react-aria-tailwind-colorpicker-popover w-auto max-h-(--available-height) overflow-auto"
      element :dialog, "flex flex-col gap-2 outline-0"
    end
  end
end
