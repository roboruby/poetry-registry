# frozen_string_literal: true

module Community
  module AssistantUiElementsMobileComposer
    # Style dictionary: the original's classes part by part, the surfaces
    # vocabulary by full name. The keyboard's two layouts key on the root's
    # data-keyboard-open, which the server sets and the controller moves
    # (class strings stay literal so Tailwind finds the group variants).
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "group/mobile-composer bg-background border-foreground/[0.07] flex w-full max-w-[19rem] flex-col gap-2.5 " \
           "rounded-t-[20px] border-t px-3 pt-3 pb-6 data-[keyboard-open=true]:pb-3"

      element :actions, "community-assistant-ui-elements-mobile-composer-actions -mx-3 flex gap-1.5 overflow-x-auto px-3 pb-0.5 " \
                        "group-data-[keyboard-open=true]/mobile-composer:hidden"
      element :action, "disabled:pointer-events-none #{S::FIELD} text-foreground/60 shrink-0 rounded-full px-3 py-1.5 text-xs whitespace-nowrap"
      element :row, "flex items-end gap-2"
      element :attach, "#{S::GHOST_BUTTON} #{S::FIELD} size-9 shrink-0 disabled:pointer-events-none disabled:opacity-30"
      element :field, "#{S::FIELD} flex min-w-0 flex-1 items-center gap-2 rounded-[18px] px-3 py-2"
      element :input, "text-foreground/85 placeholder:text-muted-foreground min-w-0 flex-1 bg-transparent text-[16px] outline-none"
      element :mic, "text-muted-foreground size-4 shrink-0"
      element :send, "#{S::INK_BUTTON} flex size-9 shrink-0 items-center justify-center rounded-full " \
                     "disabled:pointer-events-none disabled:opacity-25"
      element :send_icon, "size-4 shrink-0"
      element :stop_icon, "size-3 shrink-0 fill-current"
      element :plus_icon, "size-4 shrink-0"
      element :home_bar, "bg-foreground/15 mx-auto h-1 w-28 rounded-full group-data-[keyboard-open=true]/mobile-composer:hidden"
      element :hint, "#{S::MONO} text-muted-foreground text-center hidden group-data-[keyboard-open=true]/mobile-composer:block"
    end
  end
end
