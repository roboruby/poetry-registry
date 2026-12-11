# frozen_string_literal: true

module Community
  module AstryxComponentOutline
    # The classes the item's stylesheet reads: the links, their indent by
    # level, the active link, the track and the sliding bar are rules on
    # these classes and the data attributes beside them.
    class Style < Poetry::Core::Style
      base "astryx-component-outline"

      element :list, "astryx-component-outline-list"
      element :item, "astryx-component-outline-item"
      element :link, "astryx-component-outline-link"
      element :label, "astryx-component-outline-label"
      element :track, "astryx-component-outline-track"
      element :line, "astryx-component-outline-line"
      element :indicator, "astryx-component-outline-indicator"
      element :template, "astryx-component-outline-template"
    end
  end
end
