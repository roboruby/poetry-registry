# frozen_string_literal: true

module Community
  module MagicuiBorderBeam
    # Style dictionary: the masked border ring and the gradient dot.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 rounded-[inherit] border-(length:--border-beam-width) border-transparent mask-[linear-gradient(transparent,transparent),linear-gradient(#000,#000)] mask-intersect [mask-clip:padding-box,border-box]"

      element :dot, "community-magicui-border-beam-dot absolute aspect-square bg-linear-to-l from-(--color-from) via-(--color-to) to-transparent"
    end
  end
end
