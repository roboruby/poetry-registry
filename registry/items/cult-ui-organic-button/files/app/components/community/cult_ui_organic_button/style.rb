# frozen_string_literal: true

module Community
  module CultUiOrganicButton
    # The link's classes: a fixed-height row, its minimum width and its
    # label and icon sizes by size, the end caps filled from the surface
    # property, and the label and icon cells on that surface. The two
    # colour properties and the speed are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/organic flex w-fit max-w-full min-w-0 text-(--cult-ui-organic-button-fg) outline-none " \
           "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background " \
           "active:scale-[0.96] active:transition-transform"

      variant :size, sm: "h-9 min-h-9 min-w-[9rem] [&_[data-slot=cult-ui-organic-button-label]]:text-sm [&_[data-slot=cult-ui-organic-button-icon]_svg]:size-3.5",
                     md: "h-11 min-h-11 min-w-[10.5rem] [&_[data-slot=cult-ui-organic-button-label]]:text-base [&_[data-slot=cult-ui-organic-button-icon]_svg]:size-4",
                     lg: "h-14 min-h-14 min-w-[12rem] [&_[data-slot=cult-ui-organic-button-label]]:text-lg [&_[data-slot=cult-ui-organic-button-icon]_svg]:size-5"

      element :cap, "h-full w-auto shrink-0"
      element :cap_path, "fill-(--cult-ui-organic-button-surface)"
      element :label_cell, "flex h-full min-h-0 min-w-0 flex-1 items-center justify-start overflow-visible bg-(--cult-ui-organic-button-surface) pr-2 whitespace-nowrap " \
                           "text-(--cult-ui-organic-button-fg)"
      element :label_text, "shrink-0 leading-none font-semibold"
      element :icon_cell, "flex h-full shrink-0 items-center justify-center overflow-visible bg-(--cult-ui-organic-button-surface) whitespace-nowrap " \
                          "text-(--cult-ui-organic-button-fg)"
      element :icon_pad, "flex items-center px-0 transition-[padding] duration-(--cult-ui-organic-button-duration) ease-in-out group-hover/organic:px-2"
      element :arrow, "stroke-current transition-transform duration-100 group-hover/organic:scale-110 group-hover/organic:rotate-45"
    end
  end
end
