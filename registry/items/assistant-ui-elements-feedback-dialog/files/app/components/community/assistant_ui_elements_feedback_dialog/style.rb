# frozen_string_literal: true

module Community
  module AssistantUiElementsFeedbackDialog
    # The original's classes over the shared surfaces; the layout for the open
    # and the sent card both sit on data-sent, so a server render and the
    # controller agree. emerald-500 is the theme's success token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      PILL = "rounded-full px-2.5 py-1 text-xs transition-[background-color,color,scale] duration-150"

      base "#{S::PAPER} group flex w-full max-w-sm rounded-[20px] p-4 " \
           "data-[sent=true]:items-center data-[sent=true]:gap-2.5 data-[sent=true]:text-[13.5px] " \
           "data-[sent=false]:flex-col data-[sent=false]:gap-3"

      element :status_open, "sr-only"
      element :status_sent, "flex items-center gap-2.5"
      element :thanks_icon, "size-4 shrink-0 text-success"
      element :open, "contents"
      element :header, "flex items-center gap-2.5"
      element :tile, "flex size-7 shrink-0 items-center justify-center rounded-lg bg-foreground/[0.05] text-muted-foreground"
      element :tile_icon, "size-3.5 shrink-0"
      element :heading, "text-[13.5px] font-medium"
      element :optional, "#{S::MONO} ms-auto text-muted-foreground"
      element :reasons, "flex flex-wrap gap-1.5"
      element :pill, "#{PILL} #{S::FIELD} cursor-pointer text-muted-foreground active:scale-[0.96] hover:text-foreground/90 " \
                     "has-[:checked]:bg-foreground has-[:checked]:text-background has-[:checked]:hover:text-background " \
                     "dark:has-[:checked]:bg-foreground has-[:focus-visible]:ring-1 has-[:focus-visible]:ring-foreground/20"
      element :pill_checkbox, "sr-only"
      element :pill_static, "#{PILL} #{S::FIELD} text-muted-foreground"
      element :pill_static_active, "#{PILL} bg-foreground text-background"
      element :note, "#{S::FIELD} w-full resize-none rounded-xl px-3 py-2 text-xs text-foreground/80 outline-none " \
                     "placeholder:text-muted-foreground focus-visible:ring-1 focus-visible:ring-foreground/20"
      element :submit, "#{S::INK_BUTTON} flex h-8 items-center justify-center self-end rounded-full px-3.5 text-xs font-medium"
    end
  end
end
