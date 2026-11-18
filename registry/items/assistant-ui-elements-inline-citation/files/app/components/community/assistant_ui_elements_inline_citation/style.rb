# frozen_string_literal: true

module Community
  module AssistantUiElementsInlineCitation
    # The original's classes, verbatim, with the surfaces module's FLOATING
    # and MONO. The chip's cursor is the component's to say: the original's
    # cursor-default on the button, a pointer on the link.
    # The popup rides Poetry's hover-card panel (content_class:),
    # whose theme rule already animates it in and out; the item's
    # stylesheet tunes that to the original's 200 ms, scale 0.97, no slide.
    # duration-200 is there for that animation, and it is also a
    # transition's duration: with no transition named, every property
    # would take 200 ms to change, the left and top Poetry places the panel
    # by among them, and the card would travel up from over its chip.
    # transition-none keeps it where it is put.
    class Style < Poetry::Core::Style
      variant :kind, paragraph: "max-w-sm text-sm leading-relaxed text-foreground/90", citation: "inline-flex align-middle"

      element :chip, "ms-0.5 inline-flex h-4 min-w-4 translate-y-[-2px] items-center justify-center " \
                     "rounded-[5px] bg-foreground/[0.06] px-1 align-middle font-mono text-[10px] font-medium tabular-nums " \
                     "text-muted-foreground transition-colors hover:text-foreground/90 data-[popup-open]:bg-foreground " \
                     "data-[popup-open]:text-background motion-reduce:transition-none"
      element :popup, "#{Community::AssistantUiElementsSurfacesHelper::FLOATING} z-50 w-64 rounded-2xl p-3.5 shadow-none " \
                      "outline-none transition-none duration-200 ease-[cubic-bezier(0.23,1,0.32,1)] motion-reduce:animate-none " \
                      "community-assistant-ui-elements-inline-citation-popup"
      element :meta, "flex items-center gap-1.5"
      element :initial, "flex size-4 items-center justify-center rounded bg-foreground/[0.06] text-[9px] font-medium " \
                        "text-muted-foreground"
      element :domain, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground"
      element :date, "#{Community::AssistantUiElementsSurfacesHelper::MONO} text-muted-foreground"
      element :title, "text-[13px] leading-snug font-medium"
      element :snippet, "mt-1 text-[13px] leading-relaxed text-muted-foreground"
      element :open, "mt-3 inline-flex text-xs text-muted-foreground underline-offset-2 transition-colors " \
                     "hover:text-foreground hover:underline motion-reduce:transition-none"
    end
  end
end
