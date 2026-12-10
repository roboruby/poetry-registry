# frozen_string_literal: true

module Community
  module CultUiCutoutCard
    # The card's classes: a rounded card surface with a token border whose
    # shadow and border deepen while it is hovered or has focus inside, the
    # media with its image and overlay, the strip and the pin with their
    # curved corners, and the body's type. The shadow values, the entrance
    # and the action's reveal are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cult-ui-cutout-card relative cursor-pointer overflow-hidden rounded-[28px] border " \
           "border-border/80 bg-card text-card-foreground shadow-(--cult-ui-cutout-card-shadow) " \
           "transition-[box-shadow,border-color] duration-500 ease-[cubic-bezier(0.23,1,0.32,1)] " \
           "hover:border-border hover:shadow-(--cult-ui-cutout-card-shadow-lit) " \
           "focus-within:border-border focus-within:shadow-(--cult-ui-cutout-card-shadow-lit) dark:border-border/60"

      element :media, "relative h-72 overflow-hidden bg-muted"
      element :image, "absolute inset-0 size-full object-cover transition-transform duration-700 " \
                      "ease-[cubic-bezier(0.23,1,0.32,1)] group-hover/cult-ui-cutout-card:scale-105 " \
                      "group-focus-within/cult-ui-cutout-card:scale-105"
      element :overlay, "pointer-events-none absolute inset-0 bg-linear-to-t from-background/35 via-transparent " \
                        "to-transparent dark:from-background/50"

      # The strip at the media's bottom-left corner, and its two corners:
      # one beside its right edge, one above its top edge.
      element :inset_label, "absolute bottom-0 left-0 rounded-tr-[20px] bg-card px-5 py-3"
      element :inset_label_text, "text-muted-foreground text-[11px] font-semibold tracking-widest uppercase"
      element :inset_label_corner, "pointer-events-none absolute rotate-90 text-card"
      element :inset_label_corner_end, "-right-[31px] -bottom-px"
      element :inset_label_corner_top, "-top-[31px] -left-px"

      # The pin at the card's top-right corner, and its two corners: one
      # beside its left edge, one under its bottom edge.
      element :pin, "absolute top-0 right-0 rounded-bl-[16px] bg-primary px-4 py-2 text-sm font-semibold " \
                    "text-primary-foreground shadow-md shadow-foreground/10 ring-1 ring-border/30"
      element :pin_corner, "pointer-events-none absolute -rotate-90 text-primary"
      element :pin_corner_start, "top-0 -left-[23px]"
      element :pin_corner_bottom, "right-0 -bottom-[23px]"

      element :content, "p-6"
      element :title, "mb-2 text-xl leading-snug font-semibold text-balance text-card-foreground last:mb-0"
      element :description, "mb-4 text-sm leading-relaxed text-pretty text-muted-foreground last:mb-0"
      element :body, "mb-4 last:mb-0"
      element :footer, "flex items-center justify-between border-t border-border/80 pt-4"
      element :action, "absolute right-5 bottom-5"
    end
  end
end
