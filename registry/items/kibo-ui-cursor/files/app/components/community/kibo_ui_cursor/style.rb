# frozen_string_literal: true

module Community
  module KiboUiCursor
    # Style dictionary for the cursor: the pill hangs from the arrow's tip,
    # on the theme's secondary surface unless a body class tints it.
    class Style < Poetry::Core::Style
      base "pointer-events-none relative select-none"

      element :pointer, "size-3.5"
      element :body, "relative ml-3.5 flex flex-col whitespace-nowrap rounded-xl bg-secondary py-1 pr-3 pl-2.5 text-xs text-foreground"
      element :body_stacked, "rounded-tl [&>:first-child]:opacity-70"
    end
  end
end
