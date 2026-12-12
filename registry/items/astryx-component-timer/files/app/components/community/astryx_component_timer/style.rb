# frozen_string_literal: true

module Community
  module AstryxComponentTimer
    # The <time> carries the Text item's class and data attributes, so the
    # type scale is the Text item's rules; the timer adds nothing of its own.
    class Style < Poetry::Core::Style
      base "astryx-component-timer astryx-component-text"
    end
  end
end
