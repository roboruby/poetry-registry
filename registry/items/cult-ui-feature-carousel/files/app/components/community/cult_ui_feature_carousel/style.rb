# frozen_string_literal: true

module Community
  module CultUiFeatureCarousel
    # The feature carousel's classes: a rounded card (dark in both schemes,
    # its tokens resolving dark) with a padded body at least 450 px tall,
    # the words two thirds across, each step's pictures placed by their
    # own classes, and the pills centred along the top on a wide screen
    # (shifted right and wrapping on a narrow one, as the original's are).
    # The button lies over the whole card. Colours, the glow and every
    # motion live in the item's stylesheet, keyed on data-state.
    class Style < Poetry::Core::Style
      base "group/cult-ui-feature-carousel relative w-full min-w-0 rounded-[16px]"

      element :surface, "dark relative w-full overflow-hidden rounded-3xl border"
      element :body, "m-10 min-h-[450px] w-full"
      element :text, "flex w-4/6 flex-col gap-3"
      element :title, "text-xl font-bold tracking-tight text-foreground md:text-2xl"
      element :description, "text-sm leading-5 text-balance sm:text-base sm:leading-5"
      element :media, "absolute h-full w-full"
      element :layout, "relative h-full w-full"
      element :showcase, "absolute top-1/3 left-2/4 flex w-full -translate-x-1/2 -translate-y-[33%] flex-col gap-12 " \
                         "text-center text-2xl font-bold md:w-[60%]"
      element :image, "pointer-events-none absolute max-w-none border select-none"
      element :image_1_1, "top-[57%] left-[25%] w-[50%] rounded-[24px] transition-all duration-500 max-md:scale-[160%] " \
                          "md:top-[29%] md:left-[35px] md:group-hover/cult-ui-feature-carousel:translate-y-2"
      element :image_1_2, "top-[53%] left-[69%] w-[60%] rounded-2xl transition-all duration-500 max-md:scale-[160%] " \
                          "max-md:rounded-[24px] md:top-[21%] md:left-[calc(50%+35px+1rem)] " \
                          "md:group-hover/cult-ui-feature-carousel:-translate-y-6"
      element :image_2_1, "top-[69%] left-[25%] w-[50%] rounded-t-[24px] rounded-b-2xl transition-all duration-500 " \
                          "max-md:scale-[160%] md:top-[30%] md:left-[35px] md:group-hover/cult-ui-feature-carousel:translate-y-2"
      element :image_2_2, "top-[53%] left-[70%] w-[40%] rounded-t-[24px] rounded-b-2xl transition-all duration-500 " \
                          "max-md:scale-[140%] md:top-[25%] md:left-[calc(50%+27px+1rem)] " \
                          "md:group-hover/cult-ui-feature-carousel:-translate-y-6"
      element :image_3, "top-[50%] left-[5%] w-[90%] rounded-t-[24px] rounded-b-2xl transition-all duration-500 " \
                        "md:top-[30%] md:left-[68px]"
      element :image_4, "top-[50%] w-[90%] rounded-2xl md:top-[30%] md:left-[35px] md:w-full"
      element :progress, "absolute top-5 left-[12rem] z-50 h-full w-full md:left-0"
      element :nav, "flex justify-center px-4"
      element :list, "flex w-full flex-wrap items-start justify-start gap-2 sm:justify-center md:w-10/12"
      element :step, "relative z-50 rounded-full px-3 py-1 md:flex"
      element :row, "flex items-center gap-2 text-sm font-medium"
      element :dot, "flex size-4 shrink-0 items-center justify-center rounded-full"
      element :check, "flex"
      element :check_icon, "size-3"
      element :number, "text-xs"
      element :step_name, "text-sm font-medium"
      element :next, "absolute inset-0 z-50 cursor-pointer rounded-3xl outline-none " \
                     "focus-visible:ring-[3px] focus-visible:ring-ring/50"
    end
  end
end
