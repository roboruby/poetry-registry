# frozen_string_literal: true

module Community
  module AssistantUiTaskCard
    # The original's classes: the group column, its muted summary and Show
    # more, the transcript message with its mono role label, and the
    # result as wrapped text or a pre.
    class Style < Poetry::Core::Style
      SURFACES = Community::AssistantUiElementsSurfacesHelper

      base "w-full min-w-0 max-w-sm"

      element :group, "flex w-full max-w-sm flex-col gap-2"
      element :group_summary, "px-1 text-xs text-muted-foreground"
      element :group_lane, "w-full min-w-0"
      element :group_more, "w-fit px-1 text-xs text-muted-foreground transition-colors hover:text-foreground"
      element :transcript_message, "flex flex-col gap-1 text-xs leading-relaxed"
      element :role, "#{SURFACES::MONO} text-muted-foreground"
      element :args, "max-h-48 overflow-y-auto"
      element :args_code, "rounded-md bg-muted/50 p-2.5 text-xs break-words whitespace-pre-wrap text-foreground/90"
      element :approval, "pt-1 text-xs"
      element :form, "flex flex-col gap-2"
      element :prompt, "m-0 whitespace-pre-line text-foreground"
      element :row, "flex flex-wrap items-center gap-2"
      element :pressable, "active:scale-[0.98]"
      element :choices, "flex flex-col gap-2"
      element :confirm, "flex flex-col gap-2 pt-1 outline-none"
      element :confirm_title, "m-0 font-semibold"
      element :confirm_description, "m-0 whitespace-pre-line text-muted-foreground"
      element :confirm_row, "flex items-center gap-2"
      element :grants, "m-0 flex list-none flex-col gap-1 p-0"
      element :grant, "rounded bg-muted px-1.5 py-0.5 text-xs"
      element :error, ""
      element :error_header, "m-0 font-semibold text-muted-foreground"
      element :error_reason, "m-0 break-words whitespace-pre-line text-muted-foreground"
      element :result, ""
      element :result_text, "m-0 whitespace-pre-wrap"
      element :result_code, "m-0 overflow-x-auto whitespace-pre-wrap"
    end
  end
end
