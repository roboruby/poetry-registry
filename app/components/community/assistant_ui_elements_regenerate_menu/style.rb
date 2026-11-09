# frozen_string_literal: true

module Community
  module AssistantUiElementsRegenerateMenu
    # The original's classes live on the component as constants (they come from
    # the shared surfaces helper); this style carries the root only.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-sm flex-col gap-2"
    end
  end
end
