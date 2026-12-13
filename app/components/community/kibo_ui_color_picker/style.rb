# frozen_string_literal: true

module Community
  module KiboUiColorPicker
    # The colour picker's classes: a column 16px apart; the plane 272px
    # tall across the full width with a crosshair, its marker a 16px white
    # ring with a dark hairline round it; a row of the eye dropper beside
    # the hue and alpha sliders 4px apart; and the output row of the format
    # Select and the read-only fields, joined edge to edge on the secondary
    # fill. The plane's layers, the rainbow, the checkerboard and the
    # sliders' thumbs are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "kibo-ui-color-picker flex size-full min-w-0 flex-col gap-4"

      element :selection, "relative h-68 w-full shrink-0 cursor-crosshair touch-none rounded outline-none " \
                          "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :marker, "pointer-events-none absolute top-(--kibo-ui-color-picker-y) left-(--kibo-ui-color-picker-x) " \
                       "size-4 -translate-x-1/2 -translate-y-1/2 rounded-full border-2 border-white " \
                       "shadow-[0_0_0_1px_rgb(0_0_0/0.5)]"

      element :controls, "flex items-center gap-4"
      element :eye_dropper, "shrink-0 text-muted-foreground"
      element :sliders, "grid w-full gap-1"
      element :slider, "h-4"

      element :output, "flex items-center gap-2"
      element :mode_select, "shrink-0"
      element :mode_trigger, "w-20 shrink-0 text-xs"
      element :mode_item, "text-xs"

      element :joined, "-space-x-px relative flex w-full min-w-0 items-center rounded-md shadow-sm"
      element :single, "w-full min-w-0 rounded-md shadow-sm"
      element :field, "h-8 rounded-r-none bg-secondary px-2 text-xs shadow-none"
      element :field_middle, "h-8 rounded-none bg-secondary px-2 text-xs shadow-none"
      element :field_alone, "h-8 w-full bg-secondary px-2 text-xs shadow-none"
      element :percent, "relative shrink-0"
      element :percent_field, "h-8 w-[3.25rem] rounded-l-none bg-secondary px-2 text-xs shadow-none"
      element :percent_sign, "absolute top-1/2 right-2 -translate-y-1/2 text-xs text-muted-foreground"
    end
  end
end
