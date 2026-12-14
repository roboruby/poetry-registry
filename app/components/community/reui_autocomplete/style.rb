# frozen_string_literal: true

module Community
  module ReuiAutocomplete
    # Style dictionary for the autocomplete. The input wears Poetry's input
    # classes under these, which set every geometry the original sets (its
    # height and padding by size, a 14px type, no shadow and no vertical
    # padding), so the field holds under every theme. The clear and trigger
    # buttons sit at the input's end, as far in as the size says. The popup
    # is the original's surface, with its scale and fade on entry; the list
    # scrolls inside it with Poetry's thin scrollbar, and a row's highlight
    # is drawn behind its content.
    class Style < Poetry::Core::Style
      base "group/reui-autocomplete relative w-full"

      element :input, "flex w-full min-w-0 rounded-md border border-input bg-transparent py-0 text-sm text-foreground " \
                      "shadow-none outline-none transition-colors placeholder:text-muted-foreground " \
                      "focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 " \
                      "aria-invalid:border-destructive aria-invalid:ring-3 aria-invalid:ring-destructive/20 " \
                      "dark:bg-input/30 dark:aria-invalid:border-destructive/50 dark:aria-invalid:ring-destructive/40 " \
                      "disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50 " \
                      "[&[readonly]]:cursor-not-allowed [&[readonly]]:bg-muted/80"
      element :input_sm, "h-7 px-2"
      element :input_default, "h-8 px-2.5"
      element :input_lg, "h-9 px-2.5"

      element :trigger, "absolute top-1/2 -translate-y-1/2 cursor-pointer ring-offset-background " \
                        "focus:ring-2 focus:ring-ring focus:ring-offset-2 focus:outline-none " \
                        "disabled:pointer-events-none has-[+[data-slot=reui-autocomplete-clear]:not([hidden])]:hidden " \
                        "group-data-[size=sm]/reui-autocomplete:end-1.5 group-data-[size=default]/reui-autocomplete:end-1.75 " \
                        "group-data-[size=lg]/reui-autocomplete:end-2"
      element :trigger_icon, "size-4 opacity-70"
      element :clear, "absolute top-1/2 -translate-y-1/2 cursor-pointer opacity-70 ring-offset-background " \
                      "transition-opacity hover:opacity-100 focus:ring-2 focus:ring-ring focus:ring-offset-2 " \
                      "focus:outline-none disabled:pointer-events-none " \
                      "group-data-[size=sm]/reui-autocomplete:end-1.5 group-data-[size=default]/reui-autocomplete:end-1.75 " \
                      "group-data-[size=lg]/reui-autocomplete:end-2"
      element :clear_icon, "size-4"

      element :content, "z-50 flex max-h-[min(var(--available-height),24rem)] w-(--anchor-width) " \
                        "max-w-(--available-width) origin-(--transform-origin) scroll-pt-2 scroll-pb-2 flex-col " \
                        "overscroll-contain rounded-md bg-popover py-0.5 text-popover-foreground shadow-md ring-1 " \
                        "ring-foreground/10 outline-none transition-[scale,opacity] starting:scale-98 " \
                        "starting:opacity-0 motion-reduce:transition-none"
      element :status, "px-2 py-1.5 text-sm text-muted-foreground empty:m-0 empty:p-0"
      element :loading, ""
      element :status_loading, "flex items-center gap-2"
      element :spinner, "size-4 animate-spin motion-reduce:animate-none"
      element :empty, "px-2 py-1.5 text-center text-sm text-muted-foreground empty:m-0 empty:p-0"
      element :list, "min-h-0 flex-1 scroll-py-1 overflow-y-auto overscroll-contain p-1 in-data-empty:hidden " \
                     "[scrollbar-color:var(--color-border)_transparent] [scrollbar-width:thin]"
      element :group, ""
      element :group_label, "px-1.5 py-1 text-xs font-medium text-muted-foreground"
      element :item, "relative flex cursor-default items-center gap-1.5 rounded-sm px-1.5 py-1 text-sm text-foreground " \
                     "outline-hidden transition-colors select-none data-disabled:pointer-events-none " \
                     "data-disabled:opacity-50 data-highlighted:relative data-highlighted:z-0 " \
                     "data-highlighted:text-foreground data-highlighted:before:absolute data-highlighted:before:inset-0 " \
                     "data-highlighted:before:z-[-1] data-highlighted:before:rounded-sm data-highlighted:before:bg-accent " \
                     "[&_svg]:pointer-events-none [&_svg]:shrink-0 [&_svg:not([class*='size-'])]:size-4 " \
                     "[&_svg:not([role=img]):not([class*=text-])]:opacity-60"
    end
  end
end
