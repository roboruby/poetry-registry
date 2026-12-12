# frozen_string_literal: true

module Community
  module AstryxComponentThumbnail
    # The classes the item's stylesheet reads. The group carries the
    # button, icon and skeleton restyles' scope classes, so its close button,
    # glyph and upload skeleton take their look; the skeleton takes the
    # element corner; the tooltip's wrapper takes no box of its own, and its
    # bubble wears the tooltip restyle.
    class Style < Poetry::Core::Style
      base "astryx-component-thumbnail astryx-component-button astryx-component-icon astryx-component-skeleton"

      element :skeleton, "astryx-component-skeleton-radius-2"
      element :remove_button, "astryx-component-thumbnail-remove-button"
      element :remove_icon, "astryx-component-icon-xsm"
      element :tooltip, "contents"
      element :bubble, "astryx-component-tooltip"
    end
  end
end
