# frozen_string_literal: true

module Community
  module AstryxComponentPagination
    # The pagination's classes: a wrapping row of the page size selector
    # and the controls, 16px apart. The root carries the button and icon
    # restyles' scopes, so the composed buttons and chevrons take the
    # original's look; the current page's fill, the dots, the ellipsis and
    # the compact edge margins are rules on the root's class in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-pagination astryx-component-button astryx-component-icon " \
           "flex flex-wrap items-center justify-between gap-4"

      element :chevron, "astryx-component-icon-md rtl:-scale-x-100"
      element :chevron_sm, "astryx-component-icon-sm rtl:-scale-x-100"
      element :page_size, "flex items-center gap-2 w-20"
      element :list, "flex min-w-0 flex-wrap items-center gap-1"
      element :ellipsis, "inline-flex shrink-0 select-none items-center justify-center text-muted-foreground"
      element :info, "flex items-center gap-1 whitespace-nowrap"
      element :dots, "flex items-center gap-1"
      element :dot, "astryx-component-pagination-dot"
      element :input_group, "inline-flex items-center gap-1 whitespace-nowrap"
      element :input_label, "select-none text-muted-foreground"
      element :input_box, "astryx-component-pagination-box shrink-0"
      element :input_total, "select-none text-muted-foreground"
    end
  end
end
