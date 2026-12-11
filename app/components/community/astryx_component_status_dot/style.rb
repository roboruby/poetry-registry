# frozen_string_literal: true

module Community
  module AstryxComponentStatusDot
    # The classes the item's stylesheet reads: the dot (its variant and
    # pulse are data attributes beside the class), its icon field, the
    # tooltip's wrapper, which takes no box of its own, and the bubble in
    # the tooltip restyle.
    class Style < Poetry::Core::Style
      base "astryx-component-status-dot"

      element :icon, "astryx-component-status-dot-icon"
      element :tooltip, "inline-flex align-middle"
      element :bubble, "astryx-component-tooltip"
    end
  end
end
