# frozen_string_literal: true

module Community
  module MagicuiPointer
    # Style dictionary: a fixed, click-through layer whose top-left corner
    # sits at the mouse (left/top are written by the controller), as the
    # original's does: its centring translate is replaced by the scale
    # animation's transform, so the arrow's tip is at the mouse and custom
    # content hangs down and to the right. Hidden at scale 0 until
    # data-active grows it in. The arrow is the theme's foreground with a
    # background-coloured outline, tilted -70 degrees as in the original.
    class Style < Poetry::Core::Style
      base "pointer-events-none fixed top-0 left-0 z-50 text-foreground " \
           "scale-0 opacity-0 transition-[scale,opacity] duration-200 ease-out " \
           "data-active:scale-100 data-active:opacity-100 motion-reduce:transition-none"

      element :arrow, "block rotate-[-70deg] stroke-background"
    end
  end
end
