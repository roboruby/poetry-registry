# frozen_string_literal: true

module Community
  module AstryxComponentAvatar
    # The classes the item's stylesheet reads: the box (its size and shape
    # are data attributes beside the class), Poetry's avatar filling it with
    # no ring of its own, the initials, the silhouette, the second photo
    # layered over them, and the status dot with its glyph or icon. The
    # tooltip's wrapper takes no box, and its bubble wears the tooltip
    # restyle.
    class Style < Poetry::Core::Style
      base "astryx-component-avatar"

      element :face, "astryx-component-avatar-face size-full after:hidden"
      element :initials, "astryx-component-avatar-initials"
      element :icon, "astryx-component-avatar-icon"
      element :fallback_image, "astryx-component-avatar-fallback-image absolute inset-0 size-full object-cover"
      element :status, "astryx-component-avatar-status"
      element :glyph, "astryx-component-avatar-glyph"
      element :status_icon, "astryx-component-avatar-status-icon"
      element :status_svg, "size-full stroke-[1.5px]"
      element :tooltip, "contents"
      element :bubble, "astryx-component-tooltip"
    end
  end
end
