# frozen_string_literal: true

module Community
  module AssistantUiElementsToolError
    # The original's card, head, message and button classes.
    class Style < Poetry::Core::Style
      base "#{Community::AssistantUiElementsSurfacesHelper::PAPER} group/tool-error flex w-full max-w-sm flex-col gap-3 rounded-2xl p-3.5"

      element :head, "flex items-center gap-2.5"
      element :icon, "size-3.5 shrink-0 text-destructive"
      element :name, "text-muted-foreground min-w-0 wrap-anywhere"
      element :target, "text-foreground/80 min-w-0 flex-1 truncate text-[13px]"
      element :attempt, "text-muted-foreground shrink-0 tabular-nums"
      element :message, "rounded-xl px-3 py-2 font-mono text-[11px] leading-relaxed break-words text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :actions, "flex items-center justify-end gap-2"
      element :form, "contents"
      element :skip, "text-muted-foreground hover:bg-foreground/[0.06] hover:text-foreground/90 h-7 rounded-full px-2.5 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96] disabled:pointer-events-none disabled:opacity-30"
      element :retry, "text-foreground/70 hover:bg-foreground/[0.06] hover:text-foreground/95 flex h-7 items-center gap-1.5 rounded-full px-2.5 text-xs font-medium transition-[background-color,color,scale] duration-150 active:scale-[0.96] disabled:pointer-events-none group-data-[exhausted=true]/tool-error:disabled:opacity-30"
      element :rotate_icon, "size-3 group-data-[retrying=true]/tool-error:hidden"
      element :spin_icon, "hidden size-3 animate-spin motion-reduce:animate-none group-data-[retrying=true]/tool-error:block"
      element :idle_label, "group-data-[retrying=true]/tool-error:hidden"
      element :busy_label, "hidden group-data-[retrying=true]/tool-error:inline"
    end
  end
end
