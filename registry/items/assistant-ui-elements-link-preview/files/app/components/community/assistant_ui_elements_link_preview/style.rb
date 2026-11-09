# frozen_string_literal: true

module Community
  module AssistantUiElementsLinkPreview
    # The surfaces paper, field and mono classes, as the original composes them.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper
      TITLE = "line-clamp-2 text-[13.5px] leading-5 font-medium text-foreground/90"

      base "#{SURFACES::PAPER} relative flex w-full max-w-sm overflow-hidden rounded-2xl outline-none " \
           "transition-transform duration-150 ease-[cubic-bezier(0.23,1,0.32,1)] hover:-translate-y-px " \
           "focus-within:ring-1 focus-within:ring-foreground/20 motion-reduce:transition-none " \
           "data-[layout=card]:flex-col data-[layout=compact]:items-stretch"

      element :frame_card, "#{SURFACES::FIELD} relative aspect-video w-full shrink-0 overflow-hidden"
      element :frame_compact, "#{SURFACES::FIELD} relative size-16 shrink-0 overflow-hidden"
      element :body, "flex min-w-0 flex-1 flex-col gap-1 p-3"
      element :row, "flex min-w-0 items-center gap-1.5"
      element :initial, "#{SURFACES::FIELD} flex size-4 shrink-0 items-center justify-center rounded-sm text-[9px] font-medium text-muted-foreground"
      element :site, "#{SURFACES::MONO} truncate text-muted-foreground"
      element :title, "#{TITLE} after:absolute after:inset-0 after:z-10"
      element :title_plain, TITLE
      element :description, "line-clamp-2 text-xs leading-relaxed text-muted-foreground"
    end
  end
end
