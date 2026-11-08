# frozen_string_literal: true

module Community
  module AssistantUiElementsDirectiveText
    # Style dictionary for directive text: an inline root and a compact chip.
    class Style < Poetry::Core::Style
      base "inline"

      element :text, "whitespace-pre-wrap"
      element :chip, "assistant-ui-badge items-baseline px-1.5! py-0.5! text-[13px]! leading-none! [&_svg]:self-center"
    end
  end
end
