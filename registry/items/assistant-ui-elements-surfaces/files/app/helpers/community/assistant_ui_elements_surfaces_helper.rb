# frozen_string_literal: true

module Community
  # The surface vocabulary the assistant-ui elements share: frozen Tailwind
  # class strings for a paper or floating surface, a field, buttons, the
  # icon and label swaps, a collapsing panel, live and mono text and a code
  # scroller. Call them by full name, so `helper :all` adds nothing bare:
  #
  #   <%= poetry_button(variant: :ghost, class: Community::AssistantUiElementsSurfacesHelper::GHOST_BUTTON) %>
  #   <div class="<%= Community::AssistantUiElementsSurfacesHelper::PAPER %> rounded-xl p-4">...</div>
  #
  # ShimmerLabel and SwapLabel are markup:
  # assistant_ui_elements_surfaces(kind: :shimmer) and (kind: :swap).
  # Every class is the original's, verbatim, except LIVE, whose raw blue is
  # the theme's info colour, and SHIMMER, which stands for tw-shimmer's `shimmer`
  # utility (Poetry's shimmer, tuned in the item's stylesheet).
  #
  # Adapted from @assistant-ui/elements-surfaces (MIT, Copyright (c) 2026
  # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
  module AssistantUiElementsSurfacesHelper
    PAPER = "bg-background border border-border/60 dark:bg-popover"

    FLOATING = "bg-background border border-border/60 dark:bg-popover"

    FIELD = "bg-foreground/[0.04] forced-colors:border dark:bg-foreground/[0.06]"

    FIELD_INTERACTIVE = "bg-foreground/[0.04] transition-colors hover:bg-foreground/[0.07] forced-colors:border " \
                        "dark:bg-foreground/[0.06] dark:hover:bg-foreground/[0.09]"

    PRESSABLE = "transition-transform duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] active:scale-[0.96] motion-reduce:transition-none"

    GHOST_BUTTON = "flex items-center justify-center rounded-full text-muted-foreground outline-hidden " \
                   "transition-[background-color,color,scale] duration-150 hover:bg-foreground/[0.06] hover:text-foreground/90 " \
                   "active:scale-[0.96] focus-visible:ring-1 focus-visible:ring-foreground/20 motion-reduce:transition-none " \
                   "dark:hover:bg-foreground/[0.09]"

    INK_BUTTON = "bg-foreground text-background transition-[opacity,scale] duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] " \
                 "hover:opacity-90 active:scale-[0.96] motion-reduce:transition-none forced-colors:border"

    ICON_SWAP = "[grid-area:1/1] transition-[opacity,scale,filter] duration-200 ease-[cubic-bezier(0.2,0,0,1)] motion-reduce:transition-none"

    ICON_SWAP_IN = "scale-100 opacity-100 blur-none"

    ICON_SWAP_OUT = "scale-[0.25] opacity-0 blur-[4px]"

    LABEL_SWAP = "col-start-1 row-start-1 flex w-max items-center gap-1.5 leading-none transition-[opacity,filter] duration-300 " \
                 "ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none"

    LABEL_SWAP_IN = "opacity-100 blur-none"

    LABEL_SWAP_OUT = "pointer-events-none select-none opacity-0 blur-[2px]"

    COLLAPSE_PANEL = "h-(--collapsible-panel-height) overflow-hidden transition-[height] duration-200 " \
                     "ease-[cubic-bezier(0.32,0.72,0,1)] data-[ending-style]:h-0 data-[starting-style]:h-0 motion-reduce:transition-none"

    # The original's text-blue-500 / dark:text-blue-400, as the theme's
    # info colour so a live or running accent follows the host's palette.
    # text-info reads the colour's text-safe shade: the chart blue, which
    # is the original's blue-500, is 3.76:1 on white. Fills, tints and
    # carets beside it keep chart-2.
    LIVE = "text-info"

    MONO = "font-mono text-[11px] tracking-tight"

    # tw-shimmer's `shimmer`: Poetry's shimmer utility, tuned to tw-shimmer's numbers
    # by the item's stylesheet, with the original's motion-reduce:animate-none.
    SHIMMER = "shimmer community-assistant-ui-elements-surfaces-shimmer motion-reduce:animate-none"

    # A scroll region for content that keeps its own whitespace: a long
    # line scrolls instead of clipping. CODE_SURFACE wraps all the rows as
    # one block (never each row: min-width: 100% resolves against the
    # scroller's visible width, so a per-row width ends every row's
    # background but the longest at the fold).
    CODE_SCROLL = "overflow-x-auto"

    CODE_SURFACE = "w-max min-w-full"

    # SwapLabel's box: the two layers share one grid cell and the width
    # follows the active one.
    SWAP_BOX = "grid overflow-x-clip transition-[width] duration-300 ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:transition-none"
  end
end
