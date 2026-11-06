# frozen_string_literal: true

module Community
  module KiboUiContributionGraph
    # Style dictionary for the graph: a column as wide as the grid, the grid
    # scrolling sideways when the page is narrower, squares shaded from the
    # muted surface up through the muted foreground.
    class Style < Poetry::Core::Style
      base "flex w-max max-w-full flex-col gap-2"

      element :calendar, "max-w-full overflow-x-auto overflow-y-hidden"
      element :svg, "block overflow-visible"
      element :block, "data-[level=0]:fill-muted data-[level=1]:fill-muted-foreground/20 data-[level=2]:fill-muted-foreground/40 " \
                      "data-[level=3]:fill-muted-foreground/60 data-[level=4]:fill-muted-foreground/80"
      element :footer, "flex flex-wrap gap-1 whitespace-nowrap sm:gap-x-4"
      element :total, "text-muted-foreground"
      element :legend, "ml-auto flex items-center gap-[3px] text-muted-foreground"
    end
  end
end
