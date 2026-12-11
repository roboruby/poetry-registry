# frozen_string_literal: true

module Community
  module CultUiShadowCard
    # Style dictionary. Layout and the layers' placement are classes; the
    # bevel's colour is a custom property the item's stylesheet sets, which
    # also holds the pixel gradient's default mesh.
    class Style < Poetry::Core::Style
      base "relative overflow-hidden rounded-sm"

      element :backdrop, "absolute"
      element :glow, "absolute"
      element :vertical_text, "absolute rotate-180 [text-orientation:mixed] [writing-mode:vertical-rl]"
      element :footer, "absolute bottom-6 left-6 flex items-end gap-3"

      # The L: a bar down the right edge and a bar along the bottom edge,
      # over everything else.
      element :bevel, "pointer-events-none absolute inset-0 z-10"
      element :bevel_side, "absolute inset-y-0 right-0 w-2 bg-(--cult-ui-shadow-card-bevel)"
      element :bevel_base, "absolute inset-x-0 bottom-0 h-2 bg-(--cult-ui-shadow-card-bevel)"

      element :pixel_gradient, "flex h-full w-full flex-col"
      element :pixel_row, "flex flex-1"
      element :pixel_cell, "flex-1"
    end
  end
end
