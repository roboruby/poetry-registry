# frozen_string_literal: true

module Community
  module ReactAriaCssColorpicker
    # Style dictionary for the picker: an unboxed button (swatch, then the
    # label) with a 2px focus outline, and a popover panel sized to its
    # 192px controls with a column of 8px gaps inside 12px of padding.
    # The root is a block and the button a flex box, as the original's
    # button is, so no line box adds space under the swatch.
    class Style < Poetry::Core::Style
      base "block"

      element :button, "flex items-center gap-2 rounded-sm bg-transparent p-0 text-sm text-foreground " \
                       "outline-none focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"
      element :popover, "community-react-aria-css-colorpicker-popover w-auto min-w-48 max-h-(--available-height) overflow-auto"
      element :dialog, "flex flex-col gap-2"
    end
  end
end
