# frozen_string_literal: true

module Community
  module AstryxComponentResizeHandle
    # The separator, its grab zone and its pill are drawn by the item's
    # stylesheet from their slots and the root's data attributes, in the
    # base layer, so a host's utilities on the handle win.
    class Style < Poetry::Core::Style
      base ""

      element :zone, ""
      element :pill, ""
    end
  end
end
