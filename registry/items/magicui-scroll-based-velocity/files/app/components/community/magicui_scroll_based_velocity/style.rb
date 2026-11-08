# frozen_string_literal: true

module Community
  module MagicuiScrollBasedVelocity
    # Style dictionary for the rows: a full-width stack of single-line
    # loops, as the original's relative w-full container, and a quiet pause
    # button at the right under them that shows Play while the rows are
    # paused, above any edge fade the host lays over the rows. The type
    # size is the host's, passed in class:.
    class Style < Poetry::Core::Style
      base "group/velocity relative flex w-full min-w-0 flex-col whitespace-nowrap"

      element :row, "w-full min-w-0 select-none"
      element :marquee, "gap-0"
      element :toggle, "relative z-10 self-end text-muted-foreground"
      element :pause_icon, "group-data-paused/velocity:hidden"
      element :play_icon, "hidden group-data-paused/velocity:block"
    end
  end
end
