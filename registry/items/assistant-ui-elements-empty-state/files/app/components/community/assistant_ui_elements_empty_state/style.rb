# frozen_string_literal: true

module Community
  module AssistantUiElementsEmptyState
    # Style dictionary: the column, the greeting, the pills and the composer.
    class Style < Poetry::Core::Style
      base "flex w-full max-w-md flex-col items-center gap-7"

      element :greeting, "community-assistant-ui-elements-empty-state-rise-1 text-center text-2xl font-medium tracking-tight"
      element :suggestions, "flex flex-wrap justify-center gap-2"
      element :pill, "community-assistant-ui-elements-empty-state-rise-2 rounded-full px-4 py-2 text-[13px] transition-transform duration-500 outline-none " \
                     "hover:-translate-y-px focus-visible:ring-1 focus-visible:ring-foreground/20 active:scale-[0.96]"
      element :composer, "community-assistant-ui-elements-empty-state-rise-2 flex h-13 w-full items-center justify-between rounded-full py-2 ps-5 pe-2.5"
      element :placeholder, "text-[15px] text-muted-foreground"
      element :send, "flex size-8 items-center justify-center rounded-full disabled:pointer-events-none disabled:opacity-30"
    end
  end
end
