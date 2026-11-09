# frozen_string_literal: true

module Community
  module AssistantUiContextDisplay
    # Style dictionary: the wrapper adds no markup, the base owns the look.
    class Style < Poetry::Core::Style
      base "contents"
    end
  end
end
