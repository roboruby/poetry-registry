# frozen_string_literal: true

module Community
  module CultUiOrganicCard
    # The card's classes: a rounded column clipping the body and the band,
    # the body on the surface colour, its type, the band stretched to the
    # card's width, and the footer laid over the band. The surface's
    # default, the band's hover shape, the transitions and the entrance are
    # in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cult-ui-organic-card relative flex h-full w-full max-w-[617px] flex-col overflow-hidden rounded-lg " \
           "outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50 lg:rounded-xl"

      element :body, "flex w-full flex-1 flex-col justify-between rounded-t-lg bg-(--cult-ui-organic-card-surface) p-4 " \
                     "text-foreground lg:rounded-t-xl"
      element :image, "mb-5 h-[138px] w-full rounded object-cover sm:h-[168px]"
      element :eyebrow, "mb-5 text-xs font-medium tracking-wider text-muted-foreground uppercase"
      element :title, "mb-2 text-xl font-medium text-foreground lg:text-2xl"
      element :description, "text-base leading-relaxed text-pretty text-muted-foreground lg:text-lg"
      element :band, "-mt-px -mr-px"
      element :band_path, "fill-(--cult-ui-organic-card-surface)"
      element :footer, "absolute bottom-3 flex w-full items-center justify-between px-4 md:bottom-4"
      element :footer_label, "text-base font-medium text-foreground lg:text-lg"
      element :footer_icon, "flex size-8 items-center justify-center rounded-full bg-foreground text-background"
    end
  end
end
