# frozen_string_literal: true

module Community
  module AstryxComponentProgressBar
    # The class the item's stylesheet reads: the column holding Poetry's
    # progress and the marks laid over its track. The label row, the track,
    # the fill, the marks and the disabled look are rules on this class, the
    # root's data attributes and the slots Poetry's progress and the marks
    # carry.
    class Style < Poetry::Core::Style
      base "astryx-component-progress-bar"

      element :mark, ""
    end
  end
end
