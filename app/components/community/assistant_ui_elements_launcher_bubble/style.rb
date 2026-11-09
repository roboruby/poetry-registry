# frozen_string_literal: true

module Community
  module AssistantUiElementsLauncherBubble
    # The original's classes over the shared surfaces. The icon swap and the
    # badge key on the root's data-open so the browser flip moves them.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "group/launcher flex w-full max-w-[19rem] flex-col items-end gap-2.5"

      element :panel, "#{S::FLOATING} community-assistant-ui-elements-launcher-bubble-in flex w-full flex-col gap-3 rounded-[20px] p-4"
      element :heading, "flex flex-col gap-1"
      element :greeting, "text-[13.5px] font-medium"
      element :reply, "#{S::MONO} text-muted-foreground"
      element :prompts, "flex flex-col gap-1.5"
      element :prompt, "#{S::FIELD} rounded-xl px-3 py-2 text-start text-[13px] text-foreground/70 transition-colors hover:bg-foreground/[0.07]"
      element :prompt_text, "#{S::FIELD} rounded-xl px-3 py-2 text-[13px] text-foreground/70"
      element :form, "contents"
      element :start, "#{S::INK_BUTTON} flex h-8 w-full items-center justify-center rounded-full text-xs font-medium"
      element :toggle, "#{S::INK_BUTTON} relative flex size-12 shrink-0 items-center justify-center rounded-full"
      element :bubble, "relative flex size-12 shrink-0 items-center justify-center rounded-full bg-foreground text-background"
      element :icons, "grid"
      element :chat_icon, "size-5 transition-[opacity,rotate] duration-200 [grid-area:1/1] group-data-[open=true]/launcher:rotate-90 group-data-[open=true]/launcher:opacity-0"
      element :close_icon, "size-5 transition-[opacity,rotate] duration-200 [grid-area:1/1] -rotate-90 opacity-0 group-data-[open=true]/launcher:rotate-0 group-data-[open=true]/launcher:opacity-100"
      element :unread, "#{S::MONO} absolute -top-0.5 -right-0.5 flex size-4 items-center justify-center rounded-full bg-background text-foreground tabular-nums group-data-[open=true]/launcher:hidden"
    end
  end
end
