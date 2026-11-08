# frozen_string_literal: true

module Community
  module AssistantUiTooltipIconButton
    # Style dictionary: the button at 24px with 4px of padding round a
    # 16px icon, pressing in while held (not under reduced motion), and
    # the tooltip's wrapper out of the layout so the button sits in its
    # parent's row like a lone button.
    class Style < Poetry::Core::Style
      base "size-6 p-1 motion-safe:active:scale-90"

      element :tooltip, "contents"
    end
  end
end
