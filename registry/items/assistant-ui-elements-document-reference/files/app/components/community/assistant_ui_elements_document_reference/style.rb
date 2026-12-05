# frozen_string_literal: true

module Community
  module AssistantUiElementsDocumentReference
    # The card is the surfaces paper; the anchor takes the surfaces field
    # while data-current is true (the server and the controller both write
    # it), and the others a hover tint when they are buttons.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} flex w-full max-w-sm flex-col gap-3 rounded-2xl p-3.5"

      element :header, "flex items-center gap-2.5"
      element :tile, "flex size-8 shrink-0 items-center justify-center rounded-lg bg-foreground/[0.05] text-muted-foreground"
      element :icon, "size-3.5 shrink-0"
      element :text, "flex min-w-0 flex-1 flex-col"
      element :title, "truncate text-[13.5px] font-medium"
      element :meta, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground"
      element :list, "flex flex-col gap-1.5"
      element :anchor, "flex w-full flex-col gap-1 rounded-xl px-2.5 py-2 text-start transition-colors " \
                       "data-[current=true]:bg-foreground/[0.04] data-[current=true]:forced-colors:border " \
                       "data-[current=true]:dark:bg-foreground/[0.06]"
      element :button, "cursor-pointer data-[current=false]:hover:bg-foreground/[0.035]"
      element :page, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground"
      element :quote, "border-s-2 border-foreground/15 ps-2 text-xs leading-relaxed break-words text-foreground/65"
    end
  end
end
