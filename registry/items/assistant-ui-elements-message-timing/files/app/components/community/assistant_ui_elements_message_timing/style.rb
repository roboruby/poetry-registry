# frozen_string_literal: true

module Community
  module AssistantUiElementsMessageTiming
    # The original's row classes; the entrance is the item's keyframe.
    class Style < Poetry::Core::Style
      base "community-assistant-ui-elements-message-timing flex w-full max-w-sm flex-wrap items-center gap-x-3 gap-y-1"

      element :stat, "flex items-baseline gap-1"
    end
  end
end
