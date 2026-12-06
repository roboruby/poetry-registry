# frozen_string_literal: true

module Community
  module MagicuiIconCloud
    # Style dictionary for the icon cloud: a square stage the width of the
    # original's 400 px canvas (narrower when its box is), items a tenth of
    # it centered on it and moved by translate, and the button in the top
    # right corner. The button shows Pause while the cloud turns and Play
    # when the controller marks the root data-paused.
    class Style < Poetry::Core::Style
      base "group/icon-cloud relative inline-block w-100 min-w-0 max-w-full"

      element :stage, "relative aspect-square w-full cursor-grab touch-none select-none overflow-hidden " \
                      "rounded-lg outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 " \
                      "data-dragging:cursor-grabbing"
      element :item, "pointer-events-none absolute top-[45%] left-[45%] flex size-[10%] items-center justify-center " \
                     "[&_svg]:size-full"
      element :image, "size-full rounded-full object-cover"
      # The original fills its numbered circles blue (#4444ff) with white
      # 16px Arial at its normal weight: the nearest blue token, chart-3,
      # which is the same in both schemes, with white text in both.
      element :number, "flex size-full items-center justify-center rounded-full bg-chart-3 " \
                       "text-background dark:text-foreground"
      element :toggle, "absolute top-2 right-2"
      element :pause_icon, "group-data-paused/icon-cloud:hidden"
      element :play_icon, "hidden group-data-paused/icon-cloud:block"
    end
  end
end
