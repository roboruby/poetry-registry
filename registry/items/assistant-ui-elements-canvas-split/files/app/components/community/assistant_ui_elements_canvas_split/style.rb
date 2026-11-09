# frozen_string_literal: true

module Community
  module AssistantUiElementsCanvasSplit
    # Style dictionary: the original's classes, with the surfaces module's
    # PAPER, FIELD, GHOST_BUTTON and MONO by full name.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper unless const_defined?(:SURFACES, false)

      base "#{SURFACES::PAPER} @container w-full max-w-3xl overflow-hidden rounded-[20px]"

      element :split, "flex flex-col @xl:h-80 @xl:flex-row"
      element :thread, "border-foreground/[0.07] flex flex-col gap-3 border-b p-4 @xl:w-[15rem] @xl:shrink-0 " \
                       "@xl:overflow-y-auto @xl:border-r @xl:border-b-0"
      element :message_user, "text-[13px] leading-relaxed #{SURFACES::FIELD} text-foreground/80 ms-auto rounded-2xl px-3 py-2"
      element :message_assistant, "text-[13px] leading-relaxed text-foreground/60"
      element :document, "flex min-w-0 flex-1 flex-col"
      element :header, "border-foreground/[0.07] flex items-center gap-2 border-b px-3.5 py-2.5"
      element :file_icon, "text-muted-foreground size-3.5 shrink-0"
      element :title, "min-w-0 flex-1 truncate text-[13px] font-medium"
      element :version, "#{SURFACES::MONO} text-muted-foreground shrink-0"
      element :saved, "#{SURFACES::MONO} shrink-0 transition-colors duration-300 text-success"
      element :editing, "#{SURFACES::MONO} shrink-0 transition-colors duration-300 text-muted-foreground"
      element :saved_label, "flex items-center gap-1"
      element :check_icon, "size-3"
      element :button, "#{SURFACES::GHOST_BUTTON} size-7 shrink-0 disabled:pointer-events-none disabled:opacity-30"
      element :button_icon, "size-3.5"
      element :body, "flex min-h-[9rem] flex-1 flex-col gap-1.5 overflow-y-auto p-4"
      element :line_heading, "text-[13px] leading-relaxed text-foreground/95 font-medium"
      element :line_text, "text-[13px] leading-relaxed text-foreground/65"
      element :caret, "bg-foreground/70 h-[1.05em] w-[2px] animate-pulse rounded-full motion-reduce:animate-none"
    end
  end
end
