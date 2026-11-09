# frozen_string_literal: true

module Community
  module AssistantUiShikiHighlighter
    # Style dictionary: none of its own; the base highlighter draws everything.
    class Style < Poetry::Core::Style
      base ""
    end
  end
end
