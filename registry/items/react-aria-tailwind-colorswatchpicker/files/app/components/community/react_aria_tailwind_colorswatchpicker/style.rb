# frozen_string_literal: true

module Community
  module ReactAriaTailwindColorswatchpicker
    # Style dictionary: a wrapping row with 4px gaps (a column when stacked);
    # each item is a positioned label with the focus ring of tailwind-utils
    # (ring token, 2px, offset 2px) while its radio has keyboard focus, and
    # an inner ring that shows while its radio is checked.
    class Style < Poetry::Core::Style
      base "flex flex-wrap gap-1 data-[layout=stack]:flex-col data-[layout=stack]:flex-nowrap data-[layout=stack]:items-start"

      element :item, "group/swatch relative flex w-fit rounded-xs outline-offset-2 outline-ring forced-colors:outline-[Highlight] [-webkit-tap-highlight-color:transparent] has-focus-visible:outline-2"
      element :input, "sr-only"
      element :ring, "pointer-events-none absolute top-0 left-0 hidden h-full w-full box-border rounded-md border-2 border-foreground outline-2 outline-background -outline-offset-4 forced-color-adjust-none group-has-checked/swatch:block"
    end
  end
end
