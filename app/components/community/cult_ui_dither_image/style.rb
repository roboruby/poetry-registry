# frozen_string_literal: true

module Community
  module CultUiDitherImage
    # The figure's classes. The filter, the black ground and the dot matrix
    # are in the item's stylesheet, read from the frame's custom properties
    # and its data-size.
    class Style < Poetry::Core::Style
      base "inline-flex flex-col gap-3"

      element :invert, "dark:invert"
      element :frame, "relative block w-full"
      element :image, "block w-full object-cover"
      element :stage, "relative overflow-hidden"
      element :overlay, "pointer-events-none absolute inset-0 size-full object-cover"
      element :caption, "text-sm leading-relaxed text-pretty text-muted-foreground"
    end
  end
end
