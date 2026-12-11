# frozen_string_literal: true

module Community
  module CultUiOrganicCardSmall
    # The card's classes: a link with a rounded body on the surface colour,
    # the image in a clipping frame, the band stretched to the card's
    # width, and the label and arrow laid over the band. The surface's
    # default, the text colours, the band's hover shape, the springs and
    # the press are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cult-ui-organic-card-small relative flex h-full w-full max-w-[617px] cursor-pointer flex-col rounded-2xl " \
           "outline-none focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"

      element :shell, "isolate w-full"
      element :body, "flex w-full flex-1 flex-col justify-between rounded-t-2xl bg-(--cult-ui-organic-card-small-surface) " \
                     "p-4 text-(--cult-ui-organic-card-small-ink)"
      element :frame, "relative mb-5 overflow-hidden rounded-lg"
      element :image, "h-[138px] w-full origin-center object-cover outline outline-1 -outline-offset-1 outline-black/8 sm:h-[168px]"
      element :meta, "mb-5 text-xs font-medium tracking-wider text-(--cult-ui-organic-card-small-muted) uppercase"
      element :title, "mb-2 text-xl font-normal text-balance lg:text-2xl"
      element :band, "-mt-px -mr-px h-[80px] w-full shrink-0 sm:h-[111px]"
      element :band_path, "fill-(--cult-ui-organic-card-small-surface)"
      element :label, "pointer-events-none absolute bottom-3 left-4 text-base text-(--cult-ui-organic-card-small-ink) " \
                      "md:bottom-4 lg:text-lg"
      element :arrow, "pointer-events-none absolute right-4 bottom-4 inline-flex text-(--cult-ui-organic-card-small-ink)"
    end
  end
end
