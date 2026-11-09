# frozen_string_literal: true

module Community
  module AssistantUiSyntaxHighlighter
    # Style dictionary: the root only; the code block's parts are restyled by
    # the item's stylesheet.
    class Style < Poetry::Core::Style
      base "assistant-ui-syntax-highlighter w-full min-w-0"
    end
  end
end
