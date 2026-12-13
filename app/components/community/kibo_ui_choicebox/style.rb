# frozen_string_literal: true

module Community
  module KiboUiChoicebox
    # Style dictionary for the choicebox. The root's classes go to the
    # composed radio group; the subtitle sits after the title in muted,
    # smaller, regular-weight text.
    class Style < Poetry::Core::Style
      base "w-full"

      element :subtitle, "text-xs font-normal text-muted-foreground"
    end
  end
end
