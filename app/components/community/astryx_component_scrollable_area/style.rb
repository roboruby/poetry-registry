# frozen_string_literal: true

module Community
  module AstryxComponentScrollableArea
    # The viewport's theme target. Its box, overflow and scrollbar are the
    # item's stylesheet, in the base layer, so a host's utilities win.
    class Style < Poetry::Core::Style
      base "astryx-scrollable-area"
    end
  end
end
