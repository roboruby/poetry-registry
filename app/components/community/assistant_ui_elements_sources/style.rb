# frozen_string_literal: true

module Community
  module AssistantUiElementsSources
    # The original's classes live on the component as constants (they come from
    # the shared surfaces helper); this style carries the root only.
    class Style < Poetry::Core::Style
      base "w-full max-w-sm"
    end
  end
end
