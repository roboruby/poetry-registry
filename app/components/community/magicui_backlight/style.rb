# frozen_string_literal: true

module Community
  module MagicuiBacklight
    # Style dictionary for the backlight.
    class Style < Poetry::Core::Style
      base ""

      element :svg, "absolute size-0"
      element :content, ""
    end
  end
end
