# frozen_string_literal: true

module Community
  module LucideAnimatedChartNoAxesColumnDecreasing
    # Layout only: the root sits inline beside text. The motion lives in the
    # item's stylesheet.
    class Style < Poetry::Core::Style
      base "inline-flex shrink-0 items-center justify-center"
    end
  end
end
