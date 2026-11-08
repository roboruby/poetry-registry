# frozen_string_literal: true

module Community
  module MagicuiInteractiveHoverButton
    # Style dictionary for the button: a clipping pill on the theme's
    # background and border, a dot in the primary color that scales up to
    # flood it, and an overlay in the primary foreground. Hover and focus
    # both drive the effect through the root's group.
    class Style < Poetry::Core::Style
      base "group relative inline-block w-auto cursor-pointer overflow-hidden rounded-full border bg-background p-2 px-6 " \
           "text-center font-semibold text-foreground focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"

      element :row, "flex items-center justify-center gap-2"
      element :dot, "size-2 rounded-full bg-primary transition-all duration-300 motion-reduce:transition-none " \
                    "group-hover:scale-[100.8] group-focus-visible:scale-[100.8]"
      element :label, "inline-block transition-all duration-300 motion-reduce:transition-none " \
                      "group-hover:translate-x-12 group-hover:opacity-0 group-focus-visible:translate-x-12 group-focus-visible:opacity-0"
      element :reveal, "absolute top-0 z-10 flex size-full translate-x-12 items-center justify-center gap-2 text-primary-foreground " \
                       "opacity-0 transition-all duration-300 motion-reduce:transition-none " \
                       "group-hover:-translate-x-5 group-hover:opacity-100 group-focus-visible:-translate-x-5 group-focus-visible:opacity-100"
    end
  end
end
