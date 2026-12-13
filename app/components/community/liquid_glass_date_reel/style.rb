# frozen_string_literal: true

module Community
  module LiquidGlassDateReel
    # Style dictionary for the date reel. The picker is a grid of one row:
    # the reels and Poetry's field share its columns (the field and its
    # segment row are subgrids), so every segment lies over its own reel.
    # The geometry is the original's in px, because the controller's
    # drawing is: a row is 36 px, the drum 241.92 px tall (twice its radius
    # of 3.36 rows), and the band sits at its middle, 102.96 px down. The
    # rows at rest and what Poetry's field needs to lie unseen over the
    # reels are in the item's stylesheet.
    class Style < Poetry::Core::Style
      ROW = "absolute inset-x-0 h-[36px] text-center leading-[36px] whitespace-nowrap will-change-transform"

      base "relative isolate inline-grid grid-rows-1 select-none align-middle"

      variant :mode, {
        datetime: "grid-cols-[repeat(6,auto)]",
        date: "grid-cols-[repeat(3,auto)]",
        time: "grid-cols-[repeat(3,auto)]"
      }

      # The band: one flat fill across every reel, behind the entry each one holds.
      element :band, "pointer-events-none absolute inset-x-0 top-[102.96px] z-[1] h-[36px] rounded-xl " \
                     "bg-foreground/5 dark:bg-foreground/10"
      element :reels, "col-span-full row-start-1 grid grid-cols-subgrid"
      element :reel, "relative h-[241.92px] px-2 text-lg tabular-nums in-data-disabled:opacity-50"
      # Every entry stacked in one cell, out of sight: the reel is as wide as its widest.
      element :sizer, "invisible mt-[102.96px] grid h-[36px] font-medium leading-[36px]"
      element :measure, "col-start-1 row-start-1 whitespace-nowrap"
      # The drum: every row, faint, under the band.
      element :drum, "pointer-events-none absolute inset-x-2 inset-y-0 z-0 text-muted-foreground " \
                     "in-data-[liquid-glass-date-reel-intro]:opacity-0"
      # What the band holds, sharp, over it.
      element :lens, "pointer-events-none absolute inset-x-2 top-[102.96px] z-[2] h-[36px] overflow-hidden " \
                     "font-medium text-foreground in-data-invalid:text-destructive " \
                     "in-data-[liquid-glass-date-reel-intro]:opacity-0"
      element :row, "#{ROW} top-1/2 -mt-[18px]"
      element :lens_row, "#{ROW} top-0"
      # Poetry's field: its root and its segment row take the reels' columns.
      element :field, "col-span-full row-start-1 grid grid-cols-subgrid"
    end
  end
end
