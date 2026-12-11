# frozen_string_literal: true

module Community
  module CultUiIllustrationCardGrid
    # Style dictionary for the card grid: one bordered grid, a card per
    # item with a rule between cards, and the illustration pinned to the
    # card's foot.
    class Style < Poetry::Core::Style
      base "mx-auto grid w-full max-w-5xl grid-cols-1 border lg:grid-cols-3 data-[columns=two]:lg:grid-cols-2"

      element :item, "flex flex-col gap-8 p-8 lg:h-[450px]"
      element :item_divided, "border-b lg:border-r lg:border-b-0"
      element :content, "flex flex-col gap-4"
      element :title, "text-balance font-medium text-2xl text-foreground/90 leading-8 tracking-[-0.96px]"
      element :description, "text-foreground/70"
      element :illustration, "pointer-events-none flex grow select-none items-end justify-center"
    end
  end
end
