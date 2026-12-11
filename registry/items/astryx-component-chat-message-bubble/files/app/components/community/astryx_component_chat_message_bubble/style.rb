# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageBubble
    # The classes the item's stylesheet reads: the wrapper, the name row
    # above the bubble, the bubble's own surface and the metadata row below.
    # The variant and the group are data attributes on the wrapper.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-message-bubble"

      variant :variant, filled: "", ghost: ""

      element :name, "astryx-component-chat-message-bubble-name"
      element :surface, "astryx-component-chat-message-bubble-surface"
      element :metadata, "astryx-component-chat-message-bubble-metadata"
    end
  end
end
