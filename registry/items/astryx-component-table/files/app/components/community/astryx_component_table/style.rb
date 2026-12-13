# frozen_string_literal: true

module Community
  module AstryxComponentTable
    # The class the item's stylesheet reads: the scroll region, the table,
    # its rows and cells (Poetry's table parts inside the root's class) and
    # the empty row are rules on this class, the root's data attributes and
    # the parts' slots. The sort row wears the button restyle's scope, so
    # its Sort button takes the original's ghost button look.
    class Style < Poetry::Core::Style
      base "astryx-component-table"

      element :empty, ""
      element :sort, "astryx-component-button"
      element :sort_label, ""
      element :sort_rank, ""
      element :select, ""
      element :expansion_heading, "sr-only"
      element :toggle, ""
      element :panel, ""
      element :panel_cell, ""
    end
  end
end
