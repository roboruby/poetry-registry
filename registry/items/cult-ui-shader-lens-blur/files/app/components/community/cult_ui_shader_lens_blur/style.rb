# frozen_string_literal: true

module Community
  module CultUiShaderLensBlur
    # Style dictionary for the shader's frame: the original's positioned
    # box with its 8 px corners (its black ground and its size live in the
    # item's stylesheet), the canvas over all of it, and the line of text
    # at the bottom left, in the original's light grey.
    class Style < Poetry::Core::Style
      base "relative isolate overflow-hidden rounded-[8px]"

      element :canvas, "absolute inset-0 block size-full touch-none"
      element :label, "absolute bottom-4 left-4 text-sm"
    end
  end
end
