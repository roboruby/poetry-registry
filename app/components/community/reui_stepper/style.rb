# frozen_string_literal: true

module Community
  module ReuiStepper
    # The stepper's classes, as the original sets them. The nav is the
    # stepper-nav group whose orientation lays the steps in a row or a
    # column; each item is a step group. The indicator is a 24px round
    # badge, accent while inactive and primary once reached; the separator
    # a 2px line in the muted colour that grows to fill the row, or 48px
    # tall in a column. The item's stylesheet shows the indicator's view
    # for its state.
    class Style < Poetry::Core::Style
      base "w-full"

      element :nav, "group/stepper-nav inline-flex data-[orientation=horizontal]:w-full " \
                    "data-[orientation=horizontal]:flex-row data-[orientation=vertical]:flex-col"
      element :item, "group/step flex items-center justify-center not-last:flex-1 " \
                     "group-data-[orientation=horizontal]/stepper-nav:flex-row " \
                     "group-data-[orientation=vertical]/stepper-nav:flex-col"
      element :trigger, "inline-flex cursor-pointer items-center gap-2.5 rounded-full outline-none " \
                        "focus-visible:z-10 focus-visible:border-ring focus-visible:ring-3 focus-visible:ring-ring/50 " \
                        "disabled:pointer-events-none disabled:opacity-60"
      element :indicator, "relative flex size-6 shrink-0 items-center justify-center overflow-hidden rounded-full " \
                          "border-background bg-accent text-xs text-accent-foreground " \
                          "data-[state=completed]:bg-primary data-[state=completed]:text-primary-foreground " \
                          "data-[state=active]:bg-primary data-[state=active]:text-primary-foreground"
      element :indicator_children, "absolute"
      element :indicator_view, "absolute"
      element :indicator_icon, "size-3.5"
      element :indicator_spinner, "size-3.5 animate-spin motion-reduce:animate-none"
      element :separator, "m-0.5 rounded-sm bg-muted group-data-[orientation=horizontal]/stepper-nav:h-0.5 " \
                          "group-data-[orientation=horizontal]/stepper-nav:flex-1 " \
                          "group-data-[orientation=vertical]/stepper-nav:h-12 " \
                          "group-data-[orientation=vertical]/stepper-nav:w-0.5"
      element :title, "text-sm leading-none font-medium"
      element :description, "text-sm text-muted-foreground"
      element :panel, "w-full"
      element :content, "w-full"
    end
  end
end
