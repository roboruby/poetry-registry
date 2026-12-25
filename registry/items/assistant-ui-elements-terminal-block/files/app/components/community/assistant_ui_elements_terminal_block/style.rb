# frozen_string_literal: true

module Community
  module AssistantUiElementsTerminalBlock
    # The original's classes over the shared surfaces. Each part that
    # differs on ink has a _paper and an _ink element; the original's raw
    # reds, emeralds, ambers, blues and cyans are the theme's destructive,
    # success, warning, chart-2 and info tokens. On paper a token follows
    # the scheme. Ink is dark in both schemes and the original wears its
    # dark shades there in both, so an ink colour is a dark scope of its
    # own (the dark class on the span) and reads the token's dark value
    # whatever the page's scheme. Magenta has no token: it is red and blue
    # mixed, the theme's destructive and info tokens half and half, which
    # is a magenta in the default theme, as the original's fuchsia is.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      # The mix is written on the span, not kept in a custom property on
      # the root: a property that holds var() is worked out where it is
      # declared, and on ink the tokens turn dark only on the span.
      MAGENTA = "text-[color-mix(in_oklch,var(--destructive),var(--info))]"

      # cn(ghostButton, ink && "text-background/45 hover:text-background ..."):
      # tailwind-merge drops the ghost button's text colour and hover colour.
      INK_GHOST = "#{S::GHOST_BUTTON.sub("text-muted-foreground ", "").sub("hover:text-foreground/90 ", "")} " \
                  "text-background/45 hover:text-background dark:text-muted-foreground dark:hover:text-foreground"

      ANSI_PAPER = {
        30 => "text-foreground/70", 31 => "text-destructive", 32 => "text-success", 33 => "text-warning",
        34 => "text-chart-2", 35 => MAGENTA, 36 => "text-info", 37 => "text-foreground/85",
        90 => "text-muted-foreground", 91 => "text-destructive", 92 => "text-success", 93 => "text-warning",
        94 => "text-chart-2", 95 => MAGENTA, 96 => "text-info", 97 => "text-foreground/85"
      }.freeze

      ANSI_INK = {
        30 => "text-background/70 dark:text-foreground/70", 31 => "dark text-destructive", 32 => "dark text-success",
        33 => "dark text-warning", 34 => "text-chart-2", 35 => "dark #{MAGENTA}", 36 => "dark text-info",
        37 => "text-background/90 dark:text-foreground/90", 90 => "text-background/50 dark:text-muted-foreground",
        91 => "dark text-destructive", 92 => "dark text-success", 93 => "dark text-warning", 94 => "text-chart-2",
        95 => "dark #{MAGENTA}", 96 => "dark text-info", 97 => "text-background/90 dark:text-foreground/90"
      }.freeze

      base "group/terminal-block w-full max-w-md overflow-hidden rounded-2xl font-mono text-xs"

      variant :variant, paper: S::PAPER, ink: "bg-foreground dark:bg-popover"

      element :header, "flex items-center justify-between gap-3 px-4 pt-3 pb-1.5"
      element :command_paper, "min-w-0 break-words text-foreground/90"
      element :command_ink, "min-w-0 break-words text-background/90 dark:text-foreground/90"
      element :cwd_paper, "text-muted-foreground"
      element :cwd_ink, "text-background/40 dark:text-muted-foreground"
      element :status, "flex shrink-0 items-center gap-1"
      element :failed_icon, "size-3 shrink-0 text-destructive"
      element :done_icon, "size-3 shrink-0 text-success"
      element :exit_paper, "#{S::MONO} text-muted-foreground"
      element :exit_ink, "#{S::MONO} text-background/40 dark:text-muted-foreground"
      element :exit_failed, "#{S::MONO} text-destructive"
      element :duration_paper, "#{S::MONO} text-muted-foreground"
      element :duration_ink, "#{S::MONO} text-background/40 dark:text-muted-foreground"
      element :copy_paper, "#{S::GHOST_BUTTON} size-6"
      element :copy_ink, "#{INK_GHOST} size-6"
      element :copy_icon, "size-3.5 shrink-0 group-data-[copied=true]/terminal-block:hidden"
      element :check_icon, "size-3.5 shrink-0 text-success hidden group-data-[copied=true]/terminal-block:block"
      element :spinner_paper, "size-3 shrink-0 animate-spin motion-reduce:animate-none text-muted-foreground"
      element :spinner_ink, "size-3 shrink-0 animate-spin motion-reduce:animate-none text-background/35 dark:text-muted-foreground"
      element :body_paper, "flex min-h-[8.5rem] flex-col gap-1 px-4 pt-1 pb-3.5 text-muted-foreground"
      element :body_ink, "flex min-h-[8.5rem] flex-col gap-1 px-4 pt-1 pb-3.5 text-background/55 dark:text-muted-foreground"
      element :output, "flex flex-col gap-1"
      element :line, "community-assistant-ui-elements-terminal-block-line break-words whitespace-pre-wrap"
      element :line_stderr, "community-assistant-ui-elements-terminal-block-line break-words whitespace-pre-wrap text-destructive"
      element :line_last_paper, "community-assistant-ui-elements-terminal-block-line break-words whitespace-pre-wrap text-foreground/90"
      element :line_last_ink, "community-assistant-ui-elements-terminal-block-line break-words whitespace-pre-wrap " \
                              "text-background/90 dark:text-foreground/90"
      element :toggle_paper, "#{S::GHOST_BUTTON} h-7 self-start px-2 text-xs"
      element :toggle_ink, "#{INK_GHOST} h-7 self-start px-2 text-xs"
      element :truncated_paper, "#{S::MONO} text-muted-foreground"
      element :truncated_ink, "#{S::MONO} text-background/35 dark:text-muted-foreground"
      element :cursor, "inline-block h-3 w-1.5 animate-pulse bg-chart-2/70 motion-reduce:animate-none"
      element :bold, "font-bold"
      element :dim, "opacity-60"

      ANSI_PAPER.each { |code, classes| element :"ansi_paper_#{code}", classes }
      ANSI_INK.each { |code, classes| element :"ansi_ink_#{code}", classes }
    end
  end
end
