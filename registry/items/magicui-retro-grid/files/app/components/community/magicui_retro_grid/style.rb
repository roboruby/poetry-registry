# frozen_string_literal: true

module Community
  module MagicuiRetroGrid
    # Style dictionary: an inert, clipped layer over its parent; a 200px
    # perspective; a grid six viewports wide and three tall, pivoting on
    # its top edge and scrolling half its height every 15 seconds; and a
    # fade from the page background up to transparent.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 size-full overflow-hidden [--magicui-retro-grid-line:var(--magicui-retro-grid-light)] dark:[--magicui-retro-grid-line:var(--magicui-retro-grid-dark)]"

      element :projection, "absolute inset-0 perspective-[200px]"

      element :plane, "absolute inset-0"

      element :lines, "absolute inset-[0%_0px] ml-[-200%] h-[300vh] w-[600vw] origin-[100%_0_0] -translate-y-1/2 animate-[community-magicui-retro-grid-scroll_15s_linear_infinite] motion-reduce:animate-none"

      element :fade, "absolute inset-0 bg-linear-to-t from-background to-transparent to-90%"
    end
  end
end
