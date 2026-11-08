# frozen_string_literal: true

module Community
  module AssistantUiLogos
    # Style dictionary for the logo: an inline svg that does not shrink.
    class Style < Poetry::Core::Style
      base "inline-block shrink-0"
    end
  end
end
