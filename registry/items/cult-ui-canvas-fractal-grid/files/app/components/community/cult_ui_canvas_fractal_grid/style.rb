# frozen_string_literal: true

module Community
  module CultUiCanvasFractalGrid
    # Style dictionary for the grid: a positioned root, the decorative layer
    # over all of it (clipped to the root's corners), the gradient layer
    # under the dots with its white light overlaid, and the content lifted
    # above. The dots and the gradients bring their own dictionaries; the
    # fade and the light's gradient live in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none absolute inset-0 overflow-hidden rounded-[inherit]"
      element :gradient, "absolute inset-0"
      element :overlay, "absolute inset-0 mix-blend-overlay"
      element :content, "relative"
    end
  end
end
