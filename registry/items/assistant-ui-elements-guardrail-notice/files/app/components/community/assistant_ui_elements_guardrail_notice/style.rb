# frozen_string_literal: true

module Community
  module AssistantUiElementsGuardrailNotice
    # The original's classes over the shared surfaces; amber becomes the
    # theme's warning token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      ALTERNATIVE = "-mx-1.5 rounded-lg px-1.5 py-1 text-start text-[13px] text-foreground/70"

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-[20px] p-4"

      element :header, "flex items-center gap-2.5"
      element :icon_box, "flex size-7 shrink-0 items-center justify-center rounded-lg bg-warning/12 text-warning"
      element :icon, "size-3.5 shrink-0"
      element :title, "min-w-0 flex-1 truncate text-[13.5px] font-medium"
      element :policy, "#{S::MONO} text-muted-foreground shrink-0"
      element :explanation, "text-foreground/60 text-xs leading-relaxed"
      element :alternatives, "flex flex-col gap-1.5"
      element :label, "#{S::MONO} text-muted-foreground"
      element :form, "contents"
      element :alternative, ALTERNATIVE
      element :alternative_button, "#{ALTERNATIVE} transition-colors outline-none hover:bg-foreground/[0.04] " \
                                   "hover:text-foreground/95 focus-visible:ring-1 focus-visible:ring-foreground/20 motion-reduce:transition-none"
    end
  end
end
