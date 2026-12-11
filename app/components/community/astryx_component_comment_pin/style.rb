# frozen_string_literal: true

module Community
  module AstryxComponentCommentPin
    # The classes the item's stylesheet reads: the pin and its parts, the
    # tooltip's wrapper, which takes no box of its own, and the bubble in the
    # tooltip restyle.
    class Style < Poetry::Core::Style
      base "astryx-component-comment-pin"

      element :faces, "astryx-component-comment-pin-faces"
      element :overflow, "astryx-component-avatar-group-overflow astryx-component-comment-pin-overflow"
      element :ellipsis, "astryx-component-comment-pin-ellipsis"
      element :trailing, "astryx-component-comment-pin-trailing"
      element :count, "astryx-component-comment-pin-count"
      element :tooltip, "contents"
      element :bubble, "astryx-component-tooltip"
    end
  end
end
