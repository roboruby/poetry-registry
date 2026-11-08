# frozen_string_literal: true

module Community
  module ManifestPostList
    # Style dictionary for the post list: a card panel of stacked cards, a
    # one-to-three column grid, a carousel whose slides take the full, half
    # or third width by breakpoint, and a padded full-width grid.
    class Style < Poetry::Core::Style
      base "w-full min-w-0"

      element :list, "space-y-3 rounded-lg bg-card p-3"
      element :grid, "block"
      element :carousel, "relative"
      element :fullwidth, "space-y-6 p-6"

      element :grid_cards, "grid grid-cols-1 gap-4"
      element :grid_two, "sm:grid-cols-2"
      element :grid_three, "sm:grid-cols-3"

      element :fullwidth_cards, "grid grid-cols-1 gap-6"
      element :fullwidth_2, "sm:grid-cols-2"
      element :fullwidth_3, "sm:grid-cols-2 lg:grid-cols-3"
      element :fullwidth_4, "sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4"

      element :viewport, "overflow-hidden rounded-lg"
      element :track, "flex transition-transform duration-300 ease-out motion-reduce:transition-none"
      element :slide, "w-full shrink-0 px-0.5 md:w-1/2 md:px-1.5 lg:w-1/3"
      element :carousel_foot, "mt-3 flex items-center justify-between px-2"
      element :dot, "h-1.5 w-1.5 cursor-pointer rounded-full bg-muted-foreground/30 transition-all outline-none " \
                    "focus-visible:ring-2 focus-visible:ring-ring data-[active=true]:w-4 data-[active=true]:bg-foreground motion-reduce:transition-none"
    end
  end
end
