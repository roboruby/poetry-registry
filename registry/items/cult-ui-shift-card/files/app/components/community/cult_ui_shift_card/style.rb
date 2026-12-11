# frozen_string_literal: true

module Community
  module CultUiShiftCard
    # The shift card's classes: a 280 px card (300 px from the md
    # breakpoint), at least 300 px tall, in the card colour with the
    # original's layered shadow, its header at the top and its middle at
    # the foot of a column, and the bottom panel anchored 6 px below the
    # foot. It clips its content without becoming a scroll box, so focusing
    # a control in the hidden part of the panel never scrolls it. What
    # changes while open reads the root's data-state; the timings live in
    # the item's stylesheet.
    class Style < Poetry::Core::Style
      base "group/cult-ui-shift-card relative flex min-h-[300px] w-[280px] flex-col items-center justify-between " \
           "overflow-clip rounded-xl bg-card p-3 text-sm shadow-(--cult-ui-shift-card-shadow) md:w-[300px] " \
           "hover:cursor-pointer hover:scale-[1.02]"

      element :header, "relative flex h-[46px] w-full flex-col text-primary-foreground"
      element :top, "w-full"
      element :top_animate, "hidden group-data-[state=open]/cult-ui-shift-card:contents"
      element :middle, "pb-12"
      element :middle_content, "contents group-data-[state=open]/cult-ui-shift-card:hidden"
      element :panel, "absolute inset-x-0 -bottom-1.5 flex h-[38px] flex-col gap-4 rounded-xl " \
                      "group-data-[state=open]/cult-ui-shift-card:h-[194px]"
      element :bottom, "flex w-full flex-col gap-1"
    end
  end
end
