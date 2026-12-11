# frozen_string_literal: true

module Community
  module AstryxComponentSegmentedControl
    # The class the control's stylesheet reads: the track, the segments,
    # the pill under the selected one, the sizes and the layouts are rules
    # on this class and the data attributes beside it.
    class Style < Poetry::Core::Style
      base "astryx-component-segmented-control"

      element :icon, ""
      element :label, ""
    end
  end
end
