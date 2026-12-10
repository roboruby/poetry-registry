# frozen_string_literal: true

module Community
  module CultUiBgAnimatedGradient
    # Style dictionary for the gradient: a positioned root, the decorative
    # layer over all of it (clipped to the root's corners) that the item's
    # stylesheet paints with the gradient, and the content lifted above.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none absolute inset-0 overflow-hidden rounded-[inherit]"
      element :content, "relative"
    end
  end
end
