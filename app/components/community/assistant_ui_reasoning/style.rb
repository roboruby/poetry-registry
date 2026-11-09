# frozen_string_literal: true

module Community
  module AssistantUiReasoning
    # The group wrapper takes the thread's width; the panel styles itself.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :text, "min-w-0"
    end
  end
end
