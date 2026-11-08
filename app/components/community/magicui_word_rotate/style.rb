# frozen_string_literal: true

module Community
  module MagicuiWordRotate
    # Style dictionary: the original's clipped, padded wrapper.
    class Style < Poetry::Core::Style
      base "overflow-hidden py-2"

      element :heading, ""
    end
  end
end
