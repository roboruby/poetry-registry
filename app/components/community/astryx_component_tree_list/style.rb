# frozen_string_literal: true

module Community
  module AstryxComponentTreeList
    # The classes the item's stylesheet reads: the rows, their indent,
    # their states, the chevron and the guides are rules on these classes
    # and the data attributes beside them. The root also carries the icon
    # restyle's class, so icons in a row's start and end content take the
    # original's stroke and sizes.
    class Style < Poetry::Core::Style
      base "astryx-component-tree-list astryx-component-icon"

      element :header, "astryx-component-tree-list-header"
      element :tree, "astryx-component-tree-list-tree"
      element :item, "astryx-component-tree-list-item"
      element :row_wrapper, "astryx-component-tree-list-row-wrapper"
      element :row, "astryx-component-tree-list-row"
      element :content, "astryx-component-tree-list-content"
      element :chevron, "astryx-component-tree-list-chevron"
      element :chevron_glyph, "astryx-component-tree-list-chevron-glyph"
      element :start, "astryx-component-tree-list-start"
      element :action, "astryx-component-tree-list-action"
      element :label, "astryx-component-tree-list-label"
      element :description, "astryx-component-tree-list-description"
      element :end, "astryx-component-tree-list-end"
      element :group, "astryx-component-tree-list-group"
    end
  end
end
