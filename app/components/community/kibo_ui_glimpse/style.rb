# frozen_string_literal: true

module Community
  module KiboUiGlimpse
    # Style dictionary for the glimpse. The wrapper sits in the sentence it
    # belongs to; the link is the primary colour, underlined; the card's
    # image keeps a 120:63 frame, the title one line and the description two.
    class Style < Poetry::Core::Style
      base "inline"

      element :trigger, "font-medium text-primary underline"
      element :image, "mb-4 aspect-[120/63] w-full rounded-md border object-cover"
      element :title, "truncate font-semibold text-sm"
      element :description, "line-clamp-2 text-muted-foreground text-sm"
    end
  end
end
