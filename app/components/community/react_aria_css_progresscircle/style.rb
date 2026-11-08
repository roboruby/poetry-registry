# frozen_string_literal: true

module Community
  module ReactAriaCssProgresscircle
    # Style dictionary for the ring: an inline block root, a track in the
    # primary token at 20% and an arc in the primary token, the arc starting at the
    # top and the indeterminate svg spinning.
    class Style < Poetry::Core::Style
      base "inline-block shrink-0 align-middle"

      element :svg, "block size-full"
      element :spinning, "animate-[community-react-aria-css-progresscircle-spin_0.75s_linear_infinite] motion-reduce:animate-none"
      element :track, "stroke-primary/20"
      element :arc, "stroke-primary -rotate-90 origin-center"
    end
  end
end
