# frozen_string_literal: true

module Community
  module ReuiCodeBlock
    # The code block's classes: a rounded, bordered card (or no frame for
    # ghost) holding an optional header row and the code surface. The
    # surface is a scroll region over a pre of block-level lines 24px tall
    # in 13px mono, numbered from their data-code-line in a sticky gutter
    # cell; highlighted, added, removed and diagnostic lines take tints of
    # the theme's primary, success, destructive, warning and info at 6 to
    # 14 percent. Syntax colours are Poetry's palette (cn-code-block-code
    # declares --syntax-* on the root, so a class there overrides them).
    class Style < Poetry::Core::Style
      base "cn-code-block-code group/reui-code-block relative flex min-w-0 flex-col " \
           "rounded-(--reui-code-block-radius) text-left [&[hidden]]:hidden " \
           "[--reui-code-block-radius:var(--radius-lg)] [--reui-code-block-padding:--spacing(3)] " \
           "[--reui-code-block-gutter-gap:--spacing(2.5)] [--reui-code-block-fold-width:--spacing(4.5)] " \
           "[--reui-code-block-number-pad:var(--reui-code-block-gutter-gap)] " \
           "data-[gutter-channel]:[--reui-code-block-number-pad:calc(var(--reui-code-block-gutter-gap)+var(--reui-code-block-fold-width))] " \
           "data-[has-diff]:[--reui-code-block-gutter-gap:--spacing(4)] " \
           "[--reui-code-block-line-height:1.5rem] [--reui-code-block-font-size:0.8125rem] " \
           "[--reui-code-block-copy-inset:--spacing(2)] [--reui-code-block-header-height:--spacing(9)] " \
           "[--reui-code-block-copy-top:var(--reui-code-block-copy-inset)] " \
           "data-[has-header]:[--reui-code-block-copy-top:calc(var(--reui-code-block-header-height)+1px+var(--reui-code-block-copy-inset))] " \
           "[--reui-code-block-highlight-bg:color-mix(in_oklch,var(--primary)_6%,transparent)] " \
           "dark:[--reui-code-block-highlight-bg:color-mix(in_oklch,var(--primary)_12%,transparent)] " \
           "[--reui-code-block-highlight-bar:color-mix(in_oklch,var(--primary)_60%,transparent)] " \
           "[--reui-code-block-add-bg:color-mix(in_oklch,var(--success)_8%,transparent)] " \
           "dark:[--reui-code-block-add-bg:color-mix(in_oklch,var(--success)_12%,transparent)] " \
           "[--reui-code-block-remove-bg:color-mix(in_oklch,var(--destructive)_8%,transparent)] " \
           "dark:[--reui-code-block-remove-bg:color-mix(in_oklch,var(--destructive)_12%,transparent)] " \
           "[--reui-code-block-error-bg:color-mix(in_oklch,var(--destructive)_8%,transparent)] " \
           "dark:[--reui-code-block-error-bg:color-mix(in_oklch,var(--destructive)_12%,transparent)] " \
           "[--reui-code-block-warning-bg:color-mix(in_oklch,var(--warning)_10%,transparent)] " \
           "dark:[--reui-code-block-warning-bg:color-mix(in_oklch,var(--warning)_14%,transparent)] " \
           "[--reui-code-block-info-bg:color-mix(in_oklch,var(--info)_8%,transparent)] " \
           "dark:[--reui-code-block-info-bg:color-mix(in_oklch,var(--info)_12%,transparent)] " \
           "[--reui-code-block-caret-color:var(--primary)]"

      variant :variant, {
        default: "border border-border bg-card bg-clip-padding text-card-foreground [--reui-code-block-bg:var(--card)]",
        ghost: "[--reui-code-block-bg:transparent]"
      }

      element :header, "flex min-h-9 shrink-0 items-center gap-2 border-b border-border px-3 py-0 text-sm"
      element :title, "min-w-0 truncate font-mono text-xs text-muted-foreground"
      element :language, "inline-flex shrink-0 items-center rounded-md border border-border bg-muted/60 px-1.5 " \
                         "py-0.5 font-mono text-[0.6875rem] leading-none text-muted-foreground uppercase"

      element :button, "shrink-0 [&_svg]:size-3.5"
      element :button_pinned, "absolute top-(--reui-code-block-copy-top) right-(--reui-code-block-copy-inset) z-20"
      element :button_reveal, "opacity-0 transition-opacity group-hover/reui-code-block:opacity-100 " \
                              "focus-visible:opacity-100"
      element :copy_icon, "[[data-copied]_&]:hidden"
      element :check_icon, "hidden [[data-copied]_&]:block"

      element :content, "relative min-w-0 rounded-[inherit]"
      element :content_scroll, "flex-1 overflow-hidden"
      element :status, "sr-only"
      element :viewport, "relative min-w-0 rounded-[inherit] outline-none focus-visible:ring-[3px] " \
                         "focus-visible:ring-ring/50 has-[[data-selectable]:focus-visible]:ring-[3px] " \
                         "has-[[data-selectable]:focus-visible]:ring-ring/50"
      element :viewport_scroll, "overflow-auto [scrollbar-width:thin]"
      element :pre, "w-max min-w-full py-(--reui-code-block-padding) font-mono " \
                    "text-(length:--reui-code-block-font-size) outline-none " \
                    "[--reui-code-block-gutter-width:calc(var(--reui-code-block-digits)+var(--reui-code-block-gutter-gap)+var(--reui-code-block-padding))] " \
                    "[[data-gutter-channel]_&]:[--reui-code-block-gutter-width:calc(var(--reui-code-block-digits)+var(--reui-code-block-fold-width)+var(--reui-code-block-gutter-gap)+var(--reui-code-block-padding))]"
      element :pre_numbered, "pl-(--reui-code-block-gutter-width)"
      element :pre_wrap, "w-full max-w-full min-w-0 break-words whitespace-pre-wrap"
      # The widest gutter label, in digits: whole class names, one per width.
      element :digits_2, "[--reui-code-block-digits:2ch]"
      element :digits_3, "[--reui-code-block-digits:3ch]"
      element :digits_4, "[--reui-code-block-digits:4ch]"
      element :digits_5, "[--reui-code-block-digits:5ch]"
      element :digits_6, "[--reui-code-block-digits:6ch]"
      element :digits_7, "[--reui-code-block-digits:7ch]"
      element :digits_8, "[--reui-code-block-digits:8ch]"
      element :digits_9, "[--reui-code-block-digits:9ch]"
      element :digits_10, "[--reui-code-block-digits:10ch]"
      element :digits_11, "[--reui-code-block-digits:11ch]"
      element :digits_12, "[--reui-code-block-digits:12ch]"

      # Poetry's syntax palette over the highlighter's token classes.
      element :code, "[&_:is(.k,.kd,.kn,.kp,.kr,.kt,.kv)]:text-(--syntax-keyword) " \
                     "[&_:is(.kc,.l,.ld,.m,.mb,.mf,.mh,.mi,.il,.mo,.mx)]:text-(--syntax-constant) " \
                     "[&_:is(.sb,.bp,.ne,.nl,.py,.nv,.vc,.vg,.vi,.vm,.o,.ow)]:text-(--syntax-constant) " \
                     "[&_:is(.s,.sa,.sc,.dl,.sd,.s2,.se,.sh,.sx,.s1,.ss)]:text-(--syntax-string) " \
                     "[&_:is(.nb,.nc,.no,.nn)]:text-(--syntax-entity) " \
                     "[&_:is(.na,.nt,.sr)]:text-(--syntax-markup) " \
                     "[&_:is(.nd,.nf,.fm)]:text-(--syntax-function) " \
                     "[&_:is(.c,.ch,.cd,.cm,.cp,.cpf,.c1,.cs)]:text-(--syntax-comment)"

      element :line, "relative block min-h-(--reui-code-block-line-height) w-full px-(--reui-code-block-padding) " \
                     "leading-(--reui-code-block-line-height) [&[hidden]]:hidden data-[unstreamed]:hidden " \
                     "[[data-code-line-numbers]_&]:pl-0 " \
                     "[[data-code-line-numbers]_&]:before:pointer-events-none [[data-code-line-numbers]_&]:before:sticky " \
                     "[[data-code-line-numbers]_&]:before:left-0 [[data-code-line-numbers]_&]:before:z-10 " \
                     "[[data-code-line-numbers]_&]:before:-ml-(--reui-code-block-gutter-width) " \
                     "[[data-code-line-numbers]_&]:before:inline-block " \
                     "[[data-code-line-numbers]_&]:before:w-(--reui-code-block-gutter-width) " \
                     "[[data-code-line-numbers]_&]:before:pl-(--reui-code-block-padding) " \
                     "[[data-code-line-numbers]_&]:before:pr-(--reui-code-block-number-pad) " \
                     "[[data-code-line-numbers]_&]:before:bg-(--reui-code-block-bg) " \
                     "[[data-code-line-numbers]_&]:before:text-right [[data-code-line-numbers]_&]:before:tabular-nums " \
                     "[[data-code-line-numbers]_&]:before:text-muted-foreground/50 " \
                     "[[data-code-line-numbers]_&]:before:select-none " \
                     "[[data-code-line-numbers]_&]:before:content-[attr(data-code-line)] " \
                     "[[data-code-line-numbers]_&[data-gutter]]:before:content-[attr(data-gutter)] " \
                     "[[data-code-line-numbers]_&[data-gutter]]:before:whitespace-pre " \
                     "data-[diff]:after:absolute data-[diff]:after:z-20 data-[diff]:after:left-0 " \
                     "data-[diff]:after:w-(--reui-code-block-padding) data-[diff]:after:text-center " \
                     "[[data-code-line-numbers]_&]:data-[diff]:after:-left-(--reui-code-block-gutter-gap) " \
                     "[[data-code-line-numbers]_&]:data-[diff]:after:w-(--reui-code-block-gutter-gap) " \
                     "data-[diff]:after:select-none data-[diff=add]:after:text-success " \
                     "data-[diff=remove]:after:text-destructive data-[diff=add]:after:content-['+'] " \
                     "data-[diff=remove]:after:content-['-'] " \
                     "data-[highlighted]:bg-(--reui-code-block-highlight-bg) " \
                     "data-[highlighted]:shadow-[inset_2px_0_0_0_var(--reui-code-block-highlight-bar)] " \
                     "data-[diff=add]:bg-(--reui-code-block-add-bg) data-[diff=remove]:bg-(--reui-code-block-remove-bg) " \
                     "data-[level=error]:bg-(--reui-code-block-error-bg) " \
                     "data-[level=warning]:bg-(--reui-code-block-warning-bg) " \
                     "data-[level=info]:bg-(--reui-code-block-info-bg) data-[selected]:bg-accent " \
                     "[[data-selectable]_&]:cursor-pointer [[data-selectable]_&]:data-[active]:bg-muted/40 " \
                     "data-[blurred]:opacity-40 data-[blurred]:blur-[1.5px] data-[blurred]:transition-[opacity,filter] " \
                     "group-hover/reui-code-block:data-[blurred]:opacity-100 " \
                     "group-hover/reui-code-block:data-[blurred]:blur-none " \
                     "[[data-streaming]_&]:animate-in [[data-streaming]_&]:fade-in-0 " \
                     "[[data-streaming]_&]:slide-in-from-bottom-1 [[data-streaming]_&]:duration-150 " \
                     "[[data-streaming]_&]:ease-out motion-reduce:animate-none"
      element :line_text, ""
      element :word, "rounded-sm bg-primary/10 px-0.5 py-px ring-1 ring-primary/20 ring-inset"
      element :caret, "ml-0.5 hidden h-[0.12em] w-[0.55em] translate-y-[0.02em] animate-pulse rounded-[1px] " \
                      "bg-(--reui-code-block-caret-color) motion-reduce:animate-none " \
                      "[[data-streaming]_&]:inline-block"

      element :fold_toggle, "sticky left-[calc(var(--reui-code-block-gutter-width)-var(--reui-code-block-fold-width)-0.25rem)] " \
                            "z-20 mr-[0.25rem] -ml-[calc(var(--reui-code-block-fold-width)+0.25rem)] inline-flex " \
                            "size-(--reui-code-block-fold-width) shrink-0 " \
                            "translate-y-[calc((var(--reui-code-block-line-height)-var(--reui-code-block-fold-width))/2)] " \
                            "cursor-pointer items-center justify-center rounded-[4px] align-top text-muted-foreground " \
                            "outline-none hover:bg-muted hover:text-foreground focus-visible:ring-2 " \
                            "focus-visible:ring-ring/50 data-[state=folded]:text-muted-foreground/60"
      element :fold_open_icon, "size-3 [stroke-width:2.5] [[data-state=folded]>&]:hidden"
      element :fold_closed_icon, "hidden size-3 [stroke-width:2.5] [[data-state=folded]>&]:block"
      element :fold_marker, "ml-2 hidden h-(--reui-code-block-fold-width) " \
                            "translate-y-[calc((var(--reui-code-block-line-height)-var(--reui-code-block-fold-width))/2)] " \
                            "cursor-pointer items-center rounded-sm bg-muted/80 px-1.5 align-top text-[0.8em] " \
                            "leading-none text-muted-foreground select-none hover:bg-muted " \
                            "[[data-folded]>[data-slot=reui-code-block-line-content]>&]:inline-flex"

      element :line_actions, "z-20 items-center gap-1 font-sans whitespace-normal text-foreground select-none"
      element :line_actions_end, "absolute end-2 top-0 flex h-(--reui-code-block-line-height)"
      element :line_actions_gutter, "absolute top-1/2 left-0 flex -translate-x-1/2 -translate-y-1/2 items-center " \
                                    "justify-center"
    end
  end
end
