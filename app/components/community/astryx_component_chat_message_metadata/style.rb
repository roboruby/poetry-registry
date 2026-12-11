# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageMetadata
    # The classes the item's stylesheet reads: the row and the status
    # (icon and label). The status is a data attribute on the status part.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-message-metadata astryx-component-icon"

      element :status, "astryx-component-chat-message-metadata-status"
      element :glyph, "astryx-component-icon-xsm"
    end
  end
end
