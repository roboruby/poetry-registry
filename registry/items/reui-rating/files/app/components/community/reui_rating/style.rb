# frozen_string_literal: true

module Community
  module ReuiRating
    # The original's classes: a row of touching stars with the value a gap
    # away (8, 10 or 12px by size), the empty star in the muted colour at
    # 30%, the filled one painted in its clip's colour, and the value in
    # muted text 20px wide. An editable star is a button with a pointer
    # and a focus ring.
    class Style < Poetry::Core::Style
      base "flex items-center"

      variant :size, sm: "gap-2", default: "gap-2.5", lg: "gap-3"

      element :stars, "flex items-center"
      element :star, "relative"
      element :star_button, "cursor-pointer rounded-sm outline-hidden focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :star_empty, "text-muted-foreground/30"
      element :star_fill, "absolute top-0 left-0 h-full overflow-hidden"
      element :star_filled, "fill-current"
      element :icon_sm, "size-4"
      element :icon_default, "size-5"
      element :icon_lg, "size-6"
      element :value, "w-5 text-muted-foreground"
      element :value_sm, "text-xs"
      element :value_default, "text-sm"
      element :value_lg, "text-base"
    end
  end
end
