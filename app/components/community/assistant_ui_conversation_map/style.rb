# frozen_string_literal: true

module Community
  module AssistantUiConversationMap
    # The gutter: the rail's full height, with the original's 12 px sides and
    # 40 px ends around the ticks.
    class Style < Poetry::Core::Style
      base "flex h-full shrink-0 px-3 py-10"
    end
  end
end
