# frozen_string_literal: true

module Community
  module ReactAriaTailwindMeter
    # The wrapper fills its container, as the original's flex column does
    # (only its track is 256px wide); the readout sits over poetry_meter's
    # own at the top right. Track, fill and level
    # colours live in the item's stylesheet, keyed on the
    # react-aria-tailwind-meter data-slot and its data-level.
    class Style < Poetry::Core::Style
      base "relative block w-full max-w-full font-sans"

      element :readout, "absolute top-0 right-0 text-sm whitespace-nowrap"
      element :icon, "inline-block size-4 align-text-bottom"
    end
  end
end
