# frozen_string_literal: true

module Community
  module CultUiHaloSwitch
    # Style dictionary for the halo switch. The pill's shape, the layers and
    # the track's size is classes here; the thumb's size and look, the colours, shadows,
    # travel and spring are in the item's stylesheet, which reads data-slots
    # under the root.
    class Style < Poetry::Core::Style
      base "relative inline-flex max-w-full rounded-full"

      element :underglow, "pointer-events-none absolute inset-0 overflow-hidden rounded-full"
      element :glow_warm, "absolute inset-0 blur-2xl"
      element :glow_cool, "absolute inset-0 blur-xl"
      element :shell, "relative rounded-full border"
      element :shell_translucent, "backdrop-blur-xl backdrop-saturate-150"

      # Poetry's switch as the track: flex centres the thumb, the border is
      # transparent and the padding is the thumb's inset.
      element :track, "isolate flex shrink-0 cursor-pointer items-center justify-start rounded-full border " \
                      "border-transparent px-[3px] shadow-none outline-none " \
                      "data-[size=default]:h-[22px] data-[size=default]:w-10 " \
                      "data-[size=sm]:h-[18px] data-[size=sm]:w-[34px]"
    end
  end
end
