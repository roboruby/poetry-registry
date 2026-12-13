# frozen_string_literal: true

module Community
  module LiquidGlassSwitch
    # Style dictionary for the glass switch, as the original lays it out: the
    # switch beside a label column, the two centred on each other, the row
    # reversed when the label sits on the left. Poetry's switch takes the
    # track's size (a 137 by 60 proportion at 22, 28 or 36 px tall), its
    # on fill from the root's colour property and an outline for its focus
    # ring: once the glass draws, the item's stylesheet clears the track and
    # the thumb, and the canvas over it is the look. The canvas reaches 60
    # units past the track's left and right, 50 above it and 130 below, for
    # the lens's rim and shadow. A disabled switch dims the box, canvas
    # included, to 40%.
    class Style < Poetry::Core::Style
      base "group/liquid-glass-switch inline-flex min-w-0 items-center gap-3 data-[label-side=left]:flex-row-reverse"

      element :box, "relative inline-flex shrink-0 group-data-disabled/liquid-glass-switch:opacity-40"

      # Poetry's switch: its own ring and dimming give way to the original's
      # outline and the box's dimming.
      element :control, "cursor-pointer touch-none focus-visible:ring-0 focus-visible:outline-2 " \
                        "focus-visible:outline-offset-2 focus-visible:outline-solid focus-visible:outline-ring " \
                        "disabled:cursor-not-allowed disabled:opacity-100 " \
                        "data-checked:border-(--liquid-glass-switch-fill) data-checked:bg-(--liquid-glass-switch-fill)"
      element :control_sm, "h-[22px]! w-[50.23px]!"
      element :control_md, "h-[28px]! w-[63.93px]!"
      element :control_lg, "h-[36px]! w-[82.2px]!"

      # The canvas: 257 by 240 design units, from 60 units left of the track
      # and 50 above it (the track is 60 units tall).
      element :canvas, "pointer-events-none absolute block max-w-none"
      element :canvas_sm, "-top-[18.33px] -left-[22px] h-[88px] w-[94.23px]"
      element :canvas_md, "-top-[23.33px] -left-[28px] h-[112px] w-[119.93px]"
      element :canvas_lg, "-top-[30px] -left-[36px] h-[144px] w-[154.2px]"

      element :label, "relative flex min-w-0 cursor-pointer select-none flex-col " \
                      "group-data-disabled/liquid-glass-switch:cursor-not-allowed"
      element :text, "font-medium text-[13px] text-foreground"
      element :description, "text-[12px] text-muted-foreground"
    end
  end
end
