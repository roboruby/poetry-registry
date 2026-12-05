# frozen_string_literal: true

module Community
  module AssistantUiElementsChatPanel
    # The original's classes over the shared surfaces.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper

      base "#{S::PAPER} flex h-[270px] w-full max-w-md min-w-0 flex-col overflow-hidden rounded-[24px]"

      element :messages, "flex flex-1 flex-col gap-2.5 overflow-y-auto p-4 *:first:mt-auto"
      element :user, "#{S::FIELD} community-assistant-ui-elements-chat-panel-fade self-end rounded-2xl px-3 py-1.5 text-xs"
      element :assistant, "text-foreground/70 max-w-[85%] self-start text-xs leading-relaxed"
      element :typing, "community-assistant-ui-elements-chat-panel-fade flex gap-1 self-start px-1"
      element :dot, "bg-foreground/40 community-assistant-ui-elements-chat-panel-dot size-1 rounded-full"
      element :composer, "#{S::FIELD} mx-3 mb-3 flex h-10 shrink-0 items-center justify-between rounded-full py-1.5 ps-4 pe-1.5"
      element :placeholder, "text-muted-foreground text-[13px]"
      element :form, "contents"
      element :send, "#{S::INK_BUTTON} flex size-7 items-center justify-center rounded-full disabled:pointer-events-none disabled:opacity-30"
      element :send_icon, "size-3.5"
    end
  end
end
