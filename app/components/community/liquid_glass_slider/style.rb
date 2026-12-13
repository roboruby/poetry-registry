# frozen_string_literal: true

module Community
  module LiquidGlassSlider
    # Style dictionary for the glass slider, as the original lays it out: a
    # field at most 28rem wide, the label and the value on a row of 13 px
    # medium text over the track, and the track between its icons. The
    # area that holds Poetry's slider is as tall as the resting pill plus
    # 8 px, takes the press and the drag (Poetry's slider and the canvas
    # let the pointer through to it) and shows the focus ring when the
    # thumb inside it has the keyboard's focus. The canvas reaches past the
    # area's ends and below it, for the held lens and its shadow: 80, 80
    # and 220 design units, a unit being the track's height over 32. Poetry's
    # track, fill and thumb are sized by the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/liquid-glass-slider flex w-full min-w-0 max-w-md flex-col gap-2"

      element :header, "flex items-center justify-between px-1 font-medium text-[13px]"
      element :label, "text-foreground"
      element :value, "text-muted-foreground"

      element :row, "flex items-center gap-4 text-muted-foreground"
      element :icon, "relative z-10 shrink-0"
      element :icon_sm, "size-3.5"
      element :icon_md, "size-4"
      element :icon_lg, "size-[22px]"
      element :icon_xl, "size-[30px]"

      # The original's track: its focus ring is an outline 4 px out, round.
      element :area, "relative min-w-0 flex-1 cursor-grab touch-pan-y select-none rounded-full " \
                     "active:cursor-grabbing has-[:focus-visible]:outline-2 has-[:focus-visible]:outline-offset-4 " \
                     "has-[:focus-visible]:outline-solid has-[:focus-visible]:outline-ring"
      element :area_sm, "h-[25px]"
      element :area_md, "h-[33.5px]"
      element :area_lg, "h-[46.25px]"
      element :area_xl, "h-[63.25px]"

      element :canvas, "pointer-events-none absolute block max-w-none"
      element :canvas_sm, "-top-[7.5px] -left-[20px] h-[75px] w-[calc(100%+40px)]"
      element :canvas_md, "-top-[13.25px] -left-[30px] h-[112.5px] w-[calc(100%+60px)]"
      element :canvas_lg, "-top-[21.875px] -left-[45px] h-[168.75px] w-[calc(100%+90px)]"
      element :canvas_xl, "-top-[33.375px] -left-[65px] h-[243.75px] w-[calc(100%+130px)]"

      # Poetry's slider fills the area and lets the pointer through to it;
      # a touch that moves up or down still scrolls the page.
      element :slider, "pointer-events-none h-full touch-pan-y"
    end
  end
end
