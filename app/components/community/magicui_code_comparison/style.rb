# frozen_string_literal: true

module Community
  module MagicuiCodeComparison
    # Style dictionary: a bordered frame, two halves split by a primary-tinted
    # seam from md up, accent headers, and the VS badge over the middle. The
    # line rules (padding, diff and highlight tints, focus dimming) live in
    # the item's stylesheet under the community-magicui-code-comparison class.
    class Style < Poetry::Core::Style
      base "community-magicui-code-comparison group relative mx-auto w-full min-w-0 max-w-5xl overflow-hidden rounded-md border border-border"

      element :grid, "relative grid min-w-0 md:grid-cols-2"
      element :panel_before, "min-w-0 border-primary/20 md:border-r"
      element :panel_after, "min-w-0 border-t border-primary/20 md:border-t-0"
      element :header, "flex items-center border-b border-primary/20 bg-accent p-2 text-sm text-foreground"
      element :icon, "mr-2 size-4 shrink-0"
      element :filename, "min-w-0 truncate"
      element :side_label, "ml-auto hidden md:block"
      element :code_block, "rounded-none border-0 bg-background"
      element :code_content, "px-0 py-2 leading-4"
      element :badge, "absolute top-1/2 left-1/2 hidden size-8 -translate-x-1/2 -translate-y-1/2 items-center justify-center " \
                      "rounded-md border border-primary/20 bg-accent text-xs text-foreground md:flex"
    end
  end
end
