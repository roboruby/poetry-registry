# frozen_string_literal: true

module Community
  module AstryxComponentChatSystemMessage
    # The classes the item's stylesheet reads: the row (a default message
    # centred, or the divider's wrapper), the icon and the content. The
    # variant is a data attribute on the root. The root carries the
    # divider and icon restyle classes so a labelled line and an icon take
    # their look.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-system-message astryx-component-divider astryx-component-icon"

      variant :variant, default: "", divider: ""

      element :icon, "astryx-component-chat-system-message-icon"
      element :content, "astryx-component-chat-system-message-content"
    end
  end
end
