# frozen_string_literal: true

module Community
  module MagicuiSmoothCursor
    # Style dictionary: a fixed, click-through layer above the page,
    # centred on the point the controller springs it to (the translate,
    # rotate and scale rule lives in the item's css), hidden until
    # data-active fades it in, and never shown without a fine, hovering
    # pointer. The arrowhead is the theme's foreground with a
    # background-coloured outline.
    class Style < Poetry::Core::Style
      base "pointer-events-none fixed top-0 left-0 z-[100] text-foreground will-change-transform " \
           "opacity-0 transition-opacity duration-150 data-active:opacity-100 motion-reduce:transition-none " \
           "community-magicui-smooth-cursor"

      element :arrow, "block"
      element :outline, "stroke-background"
    end
  end
end
