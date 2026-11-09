# frozen_string_literal: true

module Community
  module AssistantUiElementsPromptLibrary
    # Style dictionary: the paper card (PAPER from elements-surfaces), the
    # field-tinted search row and preview, the rows with the original's
    # soft selected and hover tints (keyed on aria-selected), the variable
    # count and chips in mono, and the empty message.
    class Style < Poetry::Core::Style
      surfaces = Community::AssistantUiElementsSurfacesHelper

      base "#{surfaces::PAPER} flex w-full max-w-sm flex-col gap-2 rounded-2xl p-3"

      element :form, "hidden"
      element :search, "#{surfaces::FIELD} flex items-center gap-2 rounded-xl px-2.5 py-1.5"
      element :icon, "text-muted-foreground size-3.5 shrink-0"
      element :input, "text-foreground/85 placeholder:text-muted-foreground min-w-0 flex-1 bg-transparent text-[13px] outline-none"
      element :list, "flex flex-col"
      element :option, "flex items-center gap-2 rounded-xl px-2 py-1.5 text-start transition-colors " \
                       "aria-selected:bg-foreground/[0.05]"
      element :option_interactive, "flex items-center gap-2 rounded-xl px-2 py-1.5 text-start transition-colors " \
                                   "aria-selected:bg-foreground/[0.05] hover:not-aria-selected:bg-foreground/[0.03]"
      element :name, "min-w-0 flex-1 truncate text-[13px]"
      element :vars, "#{surfaces::MONO} text-muted-foreground shrink-0"
      element :empty, "text-muted-foreground block px-2 py-3 text-center text-xs break-words"
      element :preview, "#{surfaces::FIELD} community-assistant-ui-elements-prompt-library-preview " \
                        "flex flex-col gap-2 rounded-xl p-2.5"
      element :preview_item, "contents"
      element :body, "text-foreground/65 text-xs leading-relaxed break-words"
      element :chips, "flex flex-wrap gap-1"
      element :variable, "#{surfaces::MONO} bg-background/70 text-muted-foreground rounded px-1.5 py-0.5"
    end
  end
end
