# frozen_string_literal: true

module Community
  module AssistantUiMarkdownText
    # Style dictionary: the original's per-element classes, element for
    # element (the aui-md-* names kept for hosts that target them), and the
    # code header above each fenced block with its copy/check glyph swap.
    class Style < Poetry::Core::Style
      base "aui-md"

      element :h1, "aui-md-h1 mt-5 mb-2 scroll-m-20 text-xl font-semibold first:mt-0 last:mb-0"
      element :h2, "aui-md-h2 mt-5 mb-2 scroll-m-20 text-lg font-semibold first:mt-0 last:mb-0"
      element :h3, "aui-md-h3 mt-4 mb-1.5 scroll-m-20 text-base font-semibold first:mt-0 last:mb-0"
      element :h4, "aui-md-h4 mt-3.5 mb-1 scroll-m-20 text-base font-medium first:mt-0 last:mb-0"
      element :h5, "aui-md-h5 mt-3 mb-1 text-sm font-semibold first:mt-0 last:mb-0"
      element :h6, "aui-md-h6 mt-3 mb-1 text-sm font-medium first:mt-0 last:mb-0"
      element :p, "aui-md-p my-3 leading-relaxed first:mt-0 last:mb-0"
      element :a, "aui-md-a text-primary hover:text-primary/80 underline underline-offset-2"
      element :blockquote, "aui-md-blockquote border-muted-foreground/30 text-muted-foreground my-3 border-s-2 ps-4"
      element :ul, "aui-md-ul marker:text-muted-foreground my-3 ms-5 list-disc [&>li]:mt-1"
      element :ol, "aui-md-ol marker:text-muted-foreground my-3 ms-5 list-decimal [&>li]:mt-1"
      element :hr, "aui-md-hr border-muted-foreground/20 my-3"
      element :table_wrapper, "aui-md-table-wrapper my-3 overflow-x-auto"
      element :table, "aui-md-table w-full border-separate border-spacing-0"
      element :th, "aui-md-th bg-muted px-3 py-1.5 text-start font-medium first:rounded-ss-lg last:rounded-se-lg " \
                   "[[align=center]]:text-center [[align=right]]:text-right"
      element :td, "aui-md-td border-muted-foreground/20 border-s border-b px-3 py-1.5 text-start last:border-e " \
                   "[[align=center]]:text-center [[align=right]]:text-right"
      element :tr, "aui-md-tr m-0 border-b p-0 first:border-t [&:last-child>td:first-child]:rounded-es-lg " \
                   "[&:last-child>td:last-child]:rounded-ee-lg"
      element :li, "aui-md-li leading-relaxed"
      element :strong, "aui-md-strong font-semibold"
      element :sup, "aui-md-sup [&>a]:text-xs [&>a]:no-underline"
      element :pre, "aui-md-pre border-border/50 bg-muted/30 overflow-x-auto rounded-t-none rounded-b-xl border border-t-0 " \
                    "p-3.5 text-[13px] leading-relaxed"
      element :inline_code, "aui-md-inline-code bg-muted rounded-md px-1.5 py-0.5 font-mono text-[0.85em]"

      element :code_header, "aui-code-header-root group/code-header border-border/50 bg-muted/50 mt-3 flex items-center " \
                            "justify-between rounded-t-xl border border-b-0 px-3.5 py-1.5 text-xs"
      element :code_header_language, "aui-code-header-language text-muted-foreground font-medium lowercase"
      element :copy_icon, "group-data-copied/code-header:hidden"
      element :check_icon, "hidden group-data-copied/code-header:block"
    end
  end
end
