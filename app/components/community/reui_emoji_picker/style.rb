# frozen_string_literal: true

module Community
  module ReuiEmojiPicker
    # The original's classes. The root is display: contents, so the picker
    # adds no box of its own. The panel is as wide as its columns of cells
    # plus a gutter each side; its geometry (cell, glyph, header, gutter,
    # padding, columns, list height) is custom properties the item's
    # stylesheet sets by size and column count. The search, the tabs, the
    # section names, the first glyphs and the preview all start at the
    # panel's 8px padding. A cell is a ghost icon button: a muted fill
    # when highlighted, a primary tint when it is the value, and the
    # keyboard's cell the focus ring of a button.
    class Style < Poetry::Core::Style
      base "contents"

      element :panel, "flex min-h-0 w-[calc(var(--reui-emoji-picker-columns)*var(--reui-emoji-picker-cell)+var(--reui-emoji-picker-gutter)*2)] " \
                      "max-w-full min-w-0 flex-col data-disabled:pointer-events-none data-disabled:opacity-50 " \
                      "data-[columns=auto]:w-full"
      element :popup, "max-h-(--available-height) w-auto gap-0 overflow-hidden p-0"
      element :header, "flex items-center gap-2 px-(--reui-emoji-picker-padding) pt-(--reui-emoji-picker-padding) pb-2"
      element :search, "flex-1"
      element :categories, "shrink-0 border-b px-(--reui-emoji-picker-padding) first:pt-(--reui-emoji-picker-padding) " \
                           "last:pb-(--reui-emoji-picker-padding) [[data-slot=reui-emoji-picker-list]~&]:border-t " \
                           "[[data-slot=reui-emoji-picker-list]~&]:border-b-0 [[data-slot=reui-emoji-picker-list]~&]:pt-1 " \
                           "[&_[data-slot=tabs-list]]:w-full [&_[data-slot=tabs-list]]:justify-between " \
                           "[&_[data-slot=tabs-trigger]]:max-w-9 [&_[data-slot=tabs-trigger]]:min-w-0 " \
                           "[&_[data-slot=tabs-trigger]]:px-0"
      element :category_image, "size-4"
      element :list, "relative h-(--reui-emoji-picker-list-height) " \
                     "min-h-[calc(var(--reui-emoji-picker-header)+var(--reui-emoji-picker-cell)*2)] overflow-y-auto " \
                     "overscroll-contain outline-none [scrollbar-width:none] [&::-webkit-scrollbar]:hidden"
      element :grid, "pb-(--reui-emoji-picker-gutter)"
      element :section, "relative"
      element :section_header, "sticky top-0 z-1 flex h-(--reui-emoji-picker-header) items-center " \
                               "bg-(--reui-emoji-picker-surface) px-(--reui-emoji-picker-padding) pt-1 text-xs " \
                               "font-medium text-muted-foreground select-none"
      element :rows, "grid grid-cols-[repeat(var(--reui-emoji-picker-columns),minmax(0,1fr))] px-(--reui-emoji-picker-gutter)"
      element :emoji, "relative mx-auto flex size-(--reui-emoji-picker-cell) cursor-default items-center justify-center " \
                     "rounded-md text-(length:--reui-emoji-picker-emoji) transition-colors duration-100 select-none " \
                     "data-active:bg-muted aria-disabled:opacity-40 data-selected:bg-primary/10 " \
                     "data-selected:inset-ring-1 data-selected:inset-ring-primary/30 dark:data-selected:bg-primary/20 " \
                     "forced-colors:data-active:outline-2 forced-colors:data-active:outline-solid " \
                     "data-keyboard:z-2 data-keyboard:border data-keyboard:border-ring " \
                     "data-keyboard:ring-[length:min(3px,var(--reui-emoji-picker-gutter))] data-keyboard:ring-ring/50"
      element :glyph, "leading-none"
      element :image, "size-[1em] object-contain"
      element :loading, "flex flex-col"
      element :loading_header, "flex h-(--reui-emoji-picker-header) items-center px-(--reui-emoji-picker-padding) pt-1"
      element :loading_bar, "h-3 w-24"
      element :loading_cell, "flex size-(--reui-emoji-picker-cell) items-center justify-center"
      element :loading_dot, "size-(--reui-emoji-picker-emoji) rounded-full"
      element :empty, "h-full"
      element :error, "h-(--reui-emoji-picker-list-height)"
      element :status, "sr-only"
      element :footer, "flex h-10 shrink-0 items-center gap-2 border-t px-(--reui-emoji-picker-padding)"
      element :preview, "flex min-w-0 flex-1 items-center gap-2 select-none"
      element :preview_emoji, "contents"
      element :preview_empty, "contents"
      element :preview_glyph, "shrink-0 text-[22px]"
      element :preview_text, "flex h-5 min-w-0 flex-1 flex-wrap items-baseline gap-x-2 overflow-hidden"
      element :preview_label, "max-w-full truncate text-sm leading-5 font-medium"
      element :preview_code, "text-xs leading-5 text-muted-foreground"
      element :preview_icon, "flex size-[22px] shrink-0 items-center justify-center text-muted-foreground [&_svg]:size-5"
      element :preview_hint, "truncate text-sm text-muted-foreground"
      element :skin_tone, "contents"
      element :tone_glyph, "text-base"
      element :value, "inline-flex items-center justify-center"
      element :value_placeholder, "contents"
      element :trigger_value, "text-lg"
      element :field, "pointer-events-none absolute size-px max-w-px opacity-0"
    end
  end
end
