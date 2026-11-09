# frozen_string_literal: true

module Community
  module AssistantUiElementsVoiceConversation
    # The original's card, orb, transcript and control classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} group/voice-conversation flex w-full max-w-xs flex-col items-center gap-4 rounded-[28px] px-5 py-5"

      element :orb, "focus-visible:ring-foreground/20 relative flex size-24 items-center justify-center rounded-full outline-none focus-visible:ring-1 disabled:cursor-default"
      element :halo, "absolute size-24 rounded-full transition-[scale,opacity] duration-200 ease-out motion-reduce:transition-none"
      element :ring, "absolute size-[4.25rem] rounded-full transition-[scale,opacity] duration-150 ease-out motion-reduce:transition-none"
      element :core, "relative size-10 rounded-full transition-[scale,background-color] duration-150 ease-out motion-reduce:transition-none"
      element :labels, "flex flex-col items-center gap-1"
      element :caption, "text-[13.5px] font-medium"
      element :hint, "text-muted-foreground group-data-[muted=true]/voice-conversation:hidden"
      element :hint_muted, "text-muted-foreground hidden group-data-[muted=true]/voice-conversation:inline"
      element :transcript, "flex min-h-[4.5rem] w-full flex-col gap-1.5"
      element :turn, "community-assistant-ui-elements-voice-conversation-in flex gap-2 text-xs leading-relaxed"
      element :role, "w-8 shrink-0"
      element :role_user, "text-muted-foreground"
      element :role_assistant, "text-chart-2/70"
      element :text, "min-w-0 flex-1 break-words"
      element :text_user, "text-muted-foreground"
      element :text_assistant, "text-foreground/80"
      element :controls, "flex items-center gap-2"
      element :mute, "size-10 disabled:pointer-events-none disabled:opacity-30 aria-pressed:bg-foreground/[0.08] aria-pressed:text-foreground/90"
      element :form, "contents"
      element :icon_on, "size-4 shrink-0 group-data-[muted=true]/voice-conversation:hidden"
      element :icon_off, "size-4 shrink-0 hidden group-data-[muted=true]/voice-conversation:block"
      element :end, "flex size-10 items-center justify-center rounded-full bg-destructive/90 text-background transition-[opacity,scale] duration-150 hover:opacity-90 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-30 motion-reduce:transition-none"
      element :end_icon, "size-4 shrink-0"
    end
  end
end
