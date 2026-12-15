# frozen_string_literal: true

module Community
  module AstryxComponentTable
    # The class the item's stylesheet reads: the scroll region, the table,
    # its rows and cells (Poetry's table parts inside the root's class) and
    # the empty row are rules on this class, the root's data attributes and
    # the parts' slots. The sort row wears the button restyle's scope, so
    # its Sort button takes the original's ghost button look. A row status
    # mark is found by its class, since a tooltip takes over its slot.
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
      element :heading, ""
      element :heading_label, ""
      element :heading_after, ""
      element :heading_below, ""
      element :group_cell, ""
      element :group, ""
      element :group_toggle, ""
      element :group_label, ""
      element :group_count, ""
      element :status, "astryx-component-table-status"
    end
  end
end
