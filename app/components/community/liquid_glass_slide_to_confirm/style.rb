# frozen_string_literal: true

module Community
  module LiquidGlassSlideToConfirm
    # Style dictionary for the glass slide to confirm: a pill track as wide
    # as its container, a white thumb inset 4 px at its start and the
    # instruction written beside it. The four sizes are the original's
    # track heights (40, 48, 56 and 96 px), type and icon sizes; the thumb,
    # the fill's box (8 px taller than the thumb on both sides, to leave the
    # swell room) and the boxes that keep both copies of the label aligned
    # follow each size. The focus mark is an outline. The canvas, the
    # resting clip of the track and the fill, the label's band of light and
    # the thumb's dark ink are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative isolate block w-full cursor-grab touch-pan-y rounded-full font-medium whitespace-nowrap " \
           "text-foreground/70 select-none dark:text-foreground/80 " \
           "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-solid " \
           "focus-visible:outline-ring aria-disabled:cursor-default " \
           "data-[disabled]:cursor-not-allowed data-[disabled]:opacity-40"

      variant :size, {
        sm: "h-10 text-[13px] [&_svg]:size-4",
        md: "h-12 text-sm [&_svg]:size-[18px]",
        lg: "h-14 text-[15px] [&_svg]:size-5",
        xl: "h-24 text-[20px] [&_svg]:size-8"
      }

      # Per size: the thumb, the fill's box, the label's box and the copy's on the fill.
      element :thumb_sm, "size-8"
      element :thumb_md, "size-10"
      element :thumb_lg, "size-12"
      element :thumb_xl, "size-[88px]"
      element :fill_sm, "h-12 w-8"
      element :fill_md, "h-14 w-10"
      element :fill_lg, "h-16 w-12"
      element :fill_xl, "h-[104px] w-[88px]"
      element :label_sm, "left-10"
      element :label_md, "left-12"
      element :label_lg, "left-14"
      element :label_xl, "left-24"
      element :copy_sm, "left-9 h-10"
      element :copy_md, "left-11 h-12"
      element :copy_lg, "left-[52px] h-14"
      element :copy_xl, "left-[92px] h-24"

      element :canvas, ""
      # The track: once confirmed its left edge retreats into the thumb, carrying the status text.
      element :track, "absolute inset-y-0 right-0 left-0"
      element :bed, "absolute inset-x-0 -inset-y-2 rounded-full bg-foreground/6 dark:bg-foreground/10"
      # The success disc is rounded, not clipped: a clip-path leaves a dark seam on its edge.
      element :done, "absolute inset-0 rounded-full opacity-0"
      element :status, "absolute top-0 right-full flex h-full items-center pr-3 text-foreground opacity-0"
      element :label, "absolute inset-y-0 right-0 flex items-center justify-center overflow-hidden px-2 " \
                      "data-[failed]:text-destructive"
      element :words, "relative"
      element :dim, ""
      element :band, "absolute inset-0 text-foreground [transform:translateX(-75%)]"
      element :lit, "absolute inset-0 [transform:translateX(75%)]"
      # The fill the thumb pulls behind it, in fill_class:'s colours, with its own copy of the label.
      element :fill, "absolute -top-1 left-1 overflow-hidden rounded-full"
      element :fill_default, "bg-primary text-primary-foreground"
      element :copy, "absolute top-1 flex items-center justify-center overflow-hidden px-2"
      # The thumb: a white disc with a dark icon, glass once the engine draws it. While the glass
      # is clear the icon takes the fill's text colour (on a bare track: white in the dark scheme).
      element :thumb, "absolute top-1 left-1 z-40 flex items-center justify-center " \
                      "text-[color:var(--liquid-glass-slide-to-confirm-thumb-ink)] transition-colors duration-150 " \
                      "[&_svg]:shrink-0"
      element :thumb_on_fill, "[[data-liquid-glass-traveling]_&]:text-[color:var(--liquid-glass-slide-to-confirm-ink)]"
      element :thumb_bare, "dark:[[data-liquid-glass-traveling]_&]:text-white"
      element :disc, "absolute inset-0 rounded-full bg-white " \
                     "shadow-[0_1px_2px_rgb(0_0_0/0.14),0_3px_8px_rgb(0_0_0/0.12)] " \
                     "[[data-liquid-glass-moving]_&]:opacity-0"
      element :mark, "relative flex"
      # With mirror:, the mark glows while the glass is clear: a faint white light just around it.
      element :mark_glow, "transition-[filter] duration-200 " \
                          "[[data-liquid-glass-traveling]_&]:[filter:drop-shadow(0_0_5px_rgb(255_255_255/0.35))]"
      element :glyph, "flex"
      element :spinner, "absolute inset-0 flex items-center justify-center opacity-0"
      element :check, "absolute inset-0 flex items-center justify-center opacity-0 " \
                      "text-[color:var(--liquid-glass-slide-to-confirm-ink)]"
      element :announcer, "sr-only"
    end
  end
end
