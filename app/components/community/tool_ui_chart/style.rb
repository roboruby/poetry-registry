# frozen_string_literal: true

module Community
  module ToolUiChart
    # Style dictionary for the chart card: full width, the plot at least
    # 200px tall, and a pointer over bars and points when clickable.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :plot, "min-h-[200px] w-full min-w-0 " \
                     "data-clickable:[&_[data-slot=chart-bar]]:cursor-pointer " \
                     "data-clickable:[&_[data-slot=chart-active-dot]]:cursor-pointer"
    end
  end
end
