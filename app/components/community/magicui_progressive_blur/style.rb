# frozen_string_literal: true

module Community
  module MagicuiProgressiveBlur
    # Style dictionary: the overlay pinned to an edge, and each blur band
    # filling it.
    class Style < Poetry::Core::Style
      base "gradient-blur pointer-events-none absolute inset-x-0 z-10"

      element :layer, "absolute inset-0"
    end
  end
end
