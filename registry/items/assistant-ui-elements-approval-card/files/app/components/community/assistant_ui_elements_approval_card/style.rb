# frozen_string_literal: true

module Community
  module AssistantUiElementsApprovalCard
    # The original's classes over the shared surfaces; red-600 becomes the
    # theme's destructive token and emerald-500 its success token.
    class Style < Poetry::Core::Style
      S = Community::AssistantUiElementsSurfacesHelper
      BUTTON = "h-8 px-3.5 text-xs font-medium whitespace-nowrap"

      base "#{S::PAPER} flex w-full max-w-sm flex-col gap-3.5 rounded-[20px] p-4"

      variant :variant, default: "", destructive: ""

      element :header, "flex items-center gap-3"
      element :tile, "flex size-9 shrink-0 items-center justify-center rounded-xl bg-foreground/[0.05] text-muted-foreground"
      element :tile_destructive, "flex size-9 shrink-0 items-center justify-center rounded-xl bg-destructive/10 text-destructive"
      element :icon, "size-4"
      element :heading, "flex min-w-0 flex-col"
      element :title, "text-[13.5px] font-medium"
      element :subtitle, "text-xs text-muted-foreground"
      element :description, "text-[13px] text-foreground/60"
      element :command, "#{S::FIELD} rounded-xl px-3.5 py-2.5 font-mono text-xs text-foreground/70 break-all"
      element :details, "#{S::FIELD} flex flex-col gap-2 rounded-xl px-3.5 py-2.5"
      element :detail, "grid grid-cols-[minmax(0,1fr)_minmax(0,2fr)] gap-4 text-xs"
      element :detail_label, "#{S::MONO} text-muted-foreground"
      element :detail_value, "break-words text-foreground/80"
      element :actions, "flex min-h-8 flex-wrap items-center justify-end gap-2"
      element :form, "contents"
      element :ghost_button, "#{S::GHOST_BUTTON} #{BUTTON}"
      element :allow_button, "#{S::INK_BUTTON} flex items-center rounded-full #{BUTTON}"
      element :allow_destructive, "flex items-center rounded-full bg-destructive text-background " \
                                  "transition-[background-color,scale] duration-150 hover:bg-destructive/90 active:scale-[0.96] " \
                                  "motion-reduce:transition-none #{BUTTON}"
      element :receipt, "community-assistant-ui-elements-approval-card-receipt flex items-center gap-2 text-xs text-muted-foreground outline-hidden"
      element :receipt_icon, "size-3.5 text-muted-foreground"
      element :receipt_spinner, "size-3.5 animate-spin text-muted-foreground motion-reduce:animate-none"
      element :receipt_check, "size-3.5 text-success"
    end
  end
end
