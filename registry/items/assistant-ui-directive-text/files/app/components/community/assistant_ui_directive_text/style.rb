# frozen_string_literal: true

module Community
  module AssistantUiDirectiveText
    # Style dictionary for the directive text part: a wrapping paragraph that
    # keeps the text's line breaks.
    class Style < Poetry::Core::Style
      base "whitespace-pre-wrap break-words"
    end
  end
end
