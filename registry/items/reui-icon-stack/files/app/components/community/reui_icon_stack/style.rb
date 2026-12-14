# frozen_string_literal: true

module Community
  module ReuiIconStack
    # The original's classes: a 72 by 80 box in the text colour whose sheets
    # are filled with the page background, and the content centred on a
    # point set by two custom properties, scaled and skewed to lie on the
    # front sheet. The properties' defaults are classes on the root, so a
    # class: can replace them.
    class Style < Poetry::Core::Style
      base "relative h-20 w-18 text-foreground [--icon-stack-content-x:71%] [--icon-stack-content-y:58%] " \
           "**:data-[slot=reui-icon-stack-layer]:fill-background"

      element :svg, "h-full w-full overflow-visible"
      element :shadow, "blur-[4px]"
      element :layer, ""
      element :content, "pointer-events-none absolute top-(--icon-stack-content-y) left-(--icon-stack-content-x) " \
                        "flex -translate-x-1/2 -translate-y-1/2 scale-x-90 -skew-y-26 items-center justify-center " \
                        "text-muted-foreground"
    end
  end
end
