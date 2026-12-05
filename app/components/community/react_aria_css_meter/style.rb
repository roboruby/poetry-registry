# frozen_string_literal: true

module Community
  module ReactAriaCssMeter
    # The wrapper is 250px wide at most, as the original; the track, fill
    # and level colours live in the item's stylesheet, keyed on the
    # react-aria-css-meter data-slot and its data-level.
    class Style < Poetry::Core::Style
      base "block w-[250px] max-w-full"
    end
  end
end
