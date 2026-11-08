# frozen_string_literal: true

module Community
  module MagicuiLens
    # Style dictionary: a clipped rounded region, and over it the zoomed
    # layer, masked to a circle at the lens's position (the mask lives in
    # the item's css), growing in from 0.58 when the lens shows.
    class Style < Poetry::Core::Style
      base "group/lens relative z-20 overflow-hidden rounded-xl outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"

      element :layer, "pointer-events-none absolute inset-0 z-50 overflow-hidden opacity-0 scale-[0.58] " \
                      "transition-[opacity,scale] duration-[var(--magicui-lens-duration)] ease-out " \
                      "group-data-[active]/lens:opacity-100 group-data-[active]/lens:scale-100 motion-reduce:transition-none"
      element :zoom, "absolute inset-0"
    end
  end
end
