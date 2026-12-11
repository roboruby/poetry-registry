# frozen_string_literal: true

module Community
  module CultUiTerminalAnimation
    # The terminal's classes: the original's demo laid out as one piece. A
    # clipped backdrop centres a column 43rem wide at most, whose window is
    # a card with a faint outline 2px off and its top corners rounded,
    # bottom flush with the backdrop. Commands and lines are monospace,
    # 10px on a phone and 14px from md. The tab list, the gradient, the
    # cursor's blink and the window's rise are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "cult-ui-terminal-animation relative flex w-full min-w-0 justify-center overflow-clip bg-background"

      variant :always_dark, { true => "dark", false => "" }

      element :image, "pointer-events-none absolute inset-0 size-full object-cover object-center"
      element :gradient, "pointer-events-none absolute inset-0"
      element :container, "relative w-full max-w-[43rem] px-3 pt-10 pb-0 md:px-0 md:pt-28"
      element :window, "relative flex min-h-112 flex-col overflow-hidden rounded-t-xl bg-card outline-1 " \
                       "outline-offset-2 outline-foreground/30"
      element :tabs, "flex-1 gap-0"
      element :content, "min-h-104 px-6 py-6 sm:px-10 sm:py-8"
      element :command_line, "flex items-center gap-2 leading-relaxed"
      element :sign, "select-none font-mono text-[10px] text-muted-foreground md:text-sm"
      element :command, "font-mono text-[10px] text-foreground md:text-sm"
      element :reader, "sr-only"
      element :cursor, "ml-0.5 inline-block h-[18px] w-[7px] translate-y-[3px] bg-muted-foreground"
      element :output, "mt-1"
      element :line, "leading-relaxed"
      element :line_text, "font-mono text-[10px] text-muted-foreground md:text-sm"
      element :prompt, "mt-1 flex items-center gap-2 leading-relaxed"
      element :prompt_sign, "select-none font-mono text-sm text-muted-foreground"
    end
  end
end
