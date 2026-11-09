# frozen_string_literal: true

module Community
  module AssistantUiElementsContextDisplay
    # Style dictionary: the three triggers, the severity colours read from
    # a data-severity attribute (normal, warning, critical), and the
    # tooltip's body.
    class Style < Poetry::Core::Style
      base "inline-flex items-center rounded-md transition-colors"

      element :tooltip, "contents"
      element :ring, "gap-1.5 px-1.5 py-1 text-xs text-muted-foreground hover:text-foreground"
      element :bar, "px-2 py-1"
      element :text, "px-2 py-1 font-mono text-xs tabular-nums text-muted-foreground hover:bg-accent hover:text-accent-foreground"
      element :popover, "block w-56 border bg-popover p-3 text-left text-popover-foreground [&_[data-slot=tooltip-arrow]]:hidden"

      element :ring_svg, "-rotate-90"
      element :ring_track, "stroke-border"
      element :ring_value, "transition-[stroke-dashoffset,stroke] duration-300 " \
                           "data-[severity=normal]:stroke-foreground data-[severity=warning]:stroke-warning data-[severity=critical]:stroke-destructive"
      element :ring_label, "font-mono tabular-nums"

      element :bar_wrap, "flex items-center gap-2"
      element :bar_label, "text-[10px] tabular-nums text-muted-foreground"
      element :track, "overflow-hidden rounded-full bg-muted inset-ring inset-ring-border forced-colors:border"
      element :fill, "h-full rounded-full transition-all duration-300 forced-color-adjust-none " \
                     "data-[severity=normal]:bg-foreground data-[severity=warning]:bg-warning data-[severity=critical]:bg-destructive"

      element :percent, "data-[severity=normal]:text-muted-foreground data-[severity=warning]:text-warning data-[severity=critical]:text-destructive"
    end
  end
end
