# frozen_string_literal: true

module Community
  module ShadcnSpaceRating03
    # Style dictionary for the scale: the question, the ends' labels at
    # either edge, and an even row of round radios, filled with the primary
    # color when chosen. Disabled, only the row of numbers and radios fades,
    # as in the original; the question and the ends' labels keep their
    # colour, and a disabled radio shows no hover.
    class Style < Poetry::Core::Style
      base "flex min-w-0 flex-col gap-3 border-0 p-0"

      element :legend, "mb-3 text-base text-foreground"
      element :ends, "flex items-center justify-between text-sm text-muted-foreground"
      element :options, "flex items-center justify-between gap-1 in-disabled:opacity-50"
      element :option, "flex flex-1 cursor-pointer flex-col items-center gap-2 in-disabled:cursor-not-allowed"
      element :number, "text-sm text-muted-foreground"
      element :radio, "size-5 shrink-0 cursor-[inherit] appearance-none rounded-full border-2 border-muted-foreground/40 transition-colors " \
                      "checked:border-primary checked:bg-primary enabled:hover:border-primary/70 " \
                      "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 focus-visible:ring-offset-background focus-visible:outline-none"
    end
  end
end
