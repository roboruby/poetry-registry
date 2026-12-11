# frozen_string_literal: true

module Community
  module CultUiStripeBgGuides
    # Style dictionary for the guides: a positioned root; a decorative layer
    # that fills it (or, not contained, the viewport behind the page); a
    # grid padded in from the layer's edges whose columns flow side by side
    # (or, responsive, fit a minimum width); a line in each column placed
    # on the column's left edge, right edge or middle; and the content
    # lifted above. The lines' colours, the glow and its keyframes live in
    # the item's stylesheet.
    class Style < Poetry::Core::Style
      base "relative"

      element :layer, "pointer-events-none data-[contained=true]:absolute data-[contained=true]:inset-0 " \
                      "data-[contained=true]:z-0 data-[contained=false]:fixed data-[contained=false]:inset-0 " \
                      "data-[contained=false]:-z-10 rounded-[inherit]"
      element :grid, "mx-auto grid size-full gap-8 px-4 sm:px-6 lg:px-24 " \
                     "data-[responsive=false]:auto-cols-fr data-[responsive=false]:grid-flow-col " \
                     "data-[responsive=true]:grid-cols-[repeat(auto-fit,minmax(var(--community-cult-ui-stripe-bg-guides-min-width,4rem),1fr))]"
      element :column, "relative h-full min-w-0"
      element :line, "absolute inset-y-0 w-px overflow-hidden data-[edge=start]:left-0 data-[edge=end]:right-0 " \
                     "data-[edge=middle]:left-1/2"
      element :glow, "absolute w-full"
      element :content, "relative z-10 h-full"
    end
  end
end
