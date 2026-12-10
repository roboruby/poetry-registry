# frozen_string_literal: true

module Community
  module CultUiFamilyDrawer
    # Style dictionary for the family drawer: the in-flow pill that opens
    # it, the round close button, the box whose height follows the view,
    # the padding round the views, a leaving view lifted over the new one,
    # and the parts a view is made of (header, title, description, the
    # full-width row and the round action). The floating sheet itself is
    # Poetry's drawer, restyled in the item's css.
    class Style < Poetry::Core::Style
      focus = "outline-none focus-visible:ring-[3px] focus-visible:ring-ring/50"

      element :trigger, "h-11 rounded-full border-border bg-background px-4 py-2 text-base font-medium shadow-none " \
                        "hover:bg-accent"
      element :close, "absolute top-7 right-8 z-10 flex size-8 cursor-pointer items-center justify-center " \
                      "rounded-full bg-muted text-muted-foreground transition-transform focus:scale-95 " \
                      "active:scale-75 #{focus}"
      element :content, "overflow-hidden"
      element :wrapper, "px-6 pt-2.5 pb-6 antialiased"
      element :stack, "relative"
      element :view, "data-exiting:pointer-events-none data-exiting:absolute data-exiting:inset-x-0 " \
                     "data-exiting:top-0"
      element :header, "mt-[21px]"
      element :title, "text-[22px] font-semibold text-foreground outline-none md:font-medium"
      element :header_title, "mt-2.5"
      element :description, "text-[17px] leading-[24px] font-medium text-muted-foreground md:font-normal"
      element :header_description, "mt-3"
      element :button, "flex h-12 w-full cursor-pointer items-center gap-[15px] rounded-[16px] bg-muted px-4 " \
                       "text-[17px] font-semibold text-foreground transition-transform focus:scale-95 " \
                       "active:scale-95 md:font-medium #{focus}"
      element :secondary_button, "flex h-12 w-full cursor-pointer items-center justify-center gap-[15px] " \
                                 "rounded-full bg-secondary text-center text-[19px] font-semibold " \
                                 "text-secondary-foreground transition-transform focus:scale-95 active:scale-95 " \
                                 "md:font-medium #{focus}"
    end
  end
end
