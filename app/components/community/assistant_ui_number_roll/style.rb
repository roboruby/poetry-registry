# frozen_string_literal: true

module Community
  module AssistantUiNumberRoll
    # Style dictionary for the number roll: an inline, unbroken number
    # with tabular figures. The rolling parts are styled by their
    # data-slot in the item's stylesheet, so the markup the controller
    # writes needs no classes.
    class Style < Poetry::Core::Style
      base "inline-block whitespace-nowrap tabular-nums"

      element :text, "sr-only"
    end
  end
end
