# frozen_string_literal: true

module Community
  module AstryxComponentMetadataList
    # The class the item's stylesheet reads: the column of title, list and
    # toggle, the tracks Poetry's metadata list takes inside it, its items,
    # labels and values, the icon and the toggle are rules on this class,
    # the root's data attributes and the parts' slots.
    class Style < Poetry::Core::Style
      base "astryx-component-metadata-list"

      element :title, ""
      element :icon, ""
      element :toggle, ""
    end
  end
end
