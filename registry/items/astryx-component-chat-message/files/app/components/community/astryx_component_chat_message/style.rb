# frozen_string_literal: true

module Community
  module AstryxComponentChatMessage
    # The classes the item's stylesheet reads: the article, Poetry's message
    # row inside it, the name and the body. The sender and the density are
    # data attributes on the article; the stylesheet turns them into the
    # row's alignment and gaps.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-message"

      variant :sender, assistant: "", user: "", system: ""
      variant :density, compact: "", balanced: "", spacious: ""

      element :row, "astryx-component-chat-message-row"
      element :name, "astryx-component-chat-message-name"
      element :body, "astryx-component-chat-message-body"
    end
  end
end
