# frozen_string_literal: true

module Community
  module CultUiLightboard
    # The lightboard's classes: a box as wide as its container, the canvas
    # a block at the left (no line gap under it), never selected or
    # scrolled by touch, with a pointer cursor when it can be drawn on.
    class Style < Poetry::Core::Style
      base "block w-full"

      element :canvas, "block touch-none select-none data-drawing:cursor-pointer"
      element :hint, "sr-only"
    end
  end
end
