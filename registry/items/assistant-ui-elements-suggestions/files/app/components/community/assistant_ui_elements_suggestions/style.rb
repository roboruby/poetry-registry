# frozen_string_literal: true

module Community
  module AssistantUiElementsSuggestions
    # The original's root and button classes; the pressed look hangs on aria-pressed.
    class Style < Poetry::Core::Style
      base "flex"

      variant :variant, {
        list: "w-full max-w-sm flex-col gap-2",
        pills: "max-w-md flex-wrap justify-center gap-2"
      }

      element :form, "contents"
      element :suggestion, "community-assistant-ui-elements-suggestions-in flex items-center text-[13px] transition-transform duration-300 hover:-translate-y-px active:scale-[0.96] aria-pressed:bg-foreground aria-pressed:text-background dark:aria-pressed:bg-foreground"
      element :suggestion_list, "w-full rounded-2xl px-4 py-2.5 text-start"
      element :suggestion_pills, "rounded-full px-4 py-2"
    end
  end
end
