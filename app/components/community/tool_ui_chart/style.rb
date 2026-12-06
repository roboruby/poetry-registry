# frozen_string_literal: true

module Community
  module ToolUiChart
    # Style dictionary for the chart card: full width, the plot at least
    # 200px tall, the last x label drawn past the plot's edge as the
    # original's is (not clipped), the legend 5px off the frame's bottom,
    # and a pointer over bars and points when clickable.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :plot, "min-h-[200px] w-full min-w-0 [&_[data-slot=chart-svg]]:overflow-visible " \
                     "[&_[data-slot=chart-legend-content]]:mb-[5px] " \
                     "data-clickable:[&_[data-slot=chart-bar]]:cursor-pointer " \
                     "data-clickable:[&_[data-slot=chart-active-dot]]:cursor-pointer"
    end
  end
end
