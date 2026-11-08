# frozen_string_literal: true

module Community
  module AssistantUiElementsShikiHighlighter
    # Style dictionary: the root only; the code block's inner parts are
    # restyled by the item's stylesheet.
    class Style < Poetry::Core::Style
      base "assistant-ui-elements-shiki-highlighter w-full min-w-0"
    end
  end
end
