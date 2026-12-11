# frozen_string_literal: true

module Community
  module AstryxComponentTable
    # The class the item's stylesheet reads: the scroll region, the table,
    # its rows and cells (Poetry's table parts inside the root's class) and
    # the empty row are rules on this class, the root's data attributes and
    # the parts' slots.
    class Style < Poetry::Core::Style
      base "astryx-component-table"

      element :empty, ""
    end
  end
end
