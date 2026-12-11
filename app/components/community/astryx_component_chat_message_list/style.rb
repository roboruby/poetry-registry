# frozen_string_literal: true

module Community
  module AstryxComponentChatMessageList
    # The class the item's stylesheet reads: the log, its column of rows,
    # the older frame, the spinner's row and the empty state are rules on
    # this class, the parts' slots and the data attributes on the log.
    class Style < Poetry::Core::Style
      base "astryx-component-chat-message-list"

      variant :density, compact: "", balanced: "", spacious: ""
      variant :align, bottom: "", top: ""

      element :column, ""
      element :older, ""
      element :loading, ""
      element :empty, ""
    end
  end
end
