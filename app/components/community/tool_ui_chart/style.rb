# frozen_string_literal: true

module Community
  module ToolUiChart
    # Style dictionary for the chart card: full width, the plot at least
    # 200px tall, the legend 5px off the frame's bottom, the hovered point
    # of a line drawn at the original's radius 6 (poetry-charts writes 4 as
    # the circle's r attribute, which a CSS r outranks), and a pointer over
    # bars and points when clickable.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :plot, "min-h-[200px] w-full min-w-0 " \
                     "[&_[data-slot=chart-legend-content]]:mb-[5px] " \
                     "[&_[data-slot=chart-active-dot]]:[r:6px] " \
                     "data-clickable:[&_[data-slot=chart-bar]]:cursor-pointer " \
                     "data-clickable:[&_[data-slot=chart-active-dot]]:cursor-pointer"
    end
  end
end
