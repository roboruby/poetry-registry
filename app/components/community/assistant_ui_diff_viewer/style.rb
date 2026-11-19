# frozen_string_literal: true

module Community
  module AssistantUiDiffViewer
    # Style dictionary for the diff viewer: a square mono panel in three
    # treatments and three type sizes, quiet file headers, and rows whose
    # added/removed tint, rule and gutter colour come from the item's
    # stylesheet (success and destructive tokens, overridable with the
    # original's --diff-* custom properties).
    class Style < Poetry::Core::Style
      base "overflow-hidden font-mono [font-variant-ligatures:none]"

      variant :variant, default: "border border-foreground/10 bg-foreground/[0.025] dark:bg-foreground/[0.04]",
                        ghost: "bg-transparent",
                        muted: "border border-foreground/10 bg-foreground/[0.06] dark:bg-foreground/[0.08]"
      variant :size, sm: "text-[11px] leading-relaxed", default: "text-[12.5px] leading-relaxed", lg: "text-[13.5px] leading-relaxed"

      element :empty, "border border-foreground/10 bg-foreground/[0.025] px-3.5 py-3 font-mono text-xs text-muted-foreground " \
                      "dark:bg-foreground/[0.04]"
      element :file, "group/aui-diff-file border-foreground/10 [contain-intrinsic-size:auto_240px] [content-visibility:auto] " \
                     "not-first:border-t"
      element :header, "group/aui-diff-copy flex h-9 items-center gap-2 border-b border-foreground/10 ps-3.5 pe-3 text-[11px] font-medium " \
                       "tracking-wide text-muted-foreground"
      element :badge, "inline-flex h-4 shrink-0 items-center border border-foreground/15 px-1 text-[9px] leading-none " \
                      "font-medium tracking-wide text-muted-foreground/70"
      element :name, "min-w-0 flex-1 truncate"
      element :old_name, "text-muted-foreground/60"
      element :arrow, "text-muted-foreground/50"
      element :new_name, "text-foreground/80"
      element :stats, "flex shrink-0 gap-1.5 text-[11px] tabular-nums"
      element :added, "text-success"
      element :removed, "text-[oklch(from_var(--destructive)_calc(l*0.85)_c_h)] dark:text-destructive"
      element :copy, "grid size-6 shrink-0 place-items-center rounded-sm text-muted-foreground transition-colors " \
                     "hover:text-foreground motion-reduce:transition-none"
      element :icon_copy, "size-3.5 group-data-copied/aui-diff-copy:hidden"
      element :icon_check, "hidden size-3.5 group-data-copied/aui-diff-copy:block"
      element :content, "overflow-x-auto py-2"
      element :line, "flex"
      element :split_line, "flex"
      element :hidden_row, "group-data-collapsed/aui-diff-file:hidden"
      element :split_left, "flex w-1/2 border-e border-foreground/10"
      element :split_right, "flex w-1/2"
      element :number, "w-10 shrink-0 px-2 text-end tabular-nums text-muted-foreground/40 select-none"
      element :indicator, "w-4 shrink-0 text-center select-none"
      element :text, "flex-1 pe-3.5 break-all whitespace-pre-wrap"
      element :footer, "flex border-t border-foreground/10 px-3.5 py-1.5"
      element :toggle, "text-[11px] font-medium text-muted-foreground transition-colors hover:text-foreground " \
                       "motion-reduce:transition-none"
      element :when_collapsed, "hidden group-data-collapsed/aui-diff-file:inline"
      element :when_expanded, "group-data-collapsed/aui-diff-file:hidden"
    end
  end
end
