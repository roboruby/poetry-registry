# frozen_string_literal: true

module Community
  module MagicuiRippleButton
    # Style dictionary for the ripple button: a bordered, clipped button on
    # the page background, its label above a layer the controller draws
    # ripples into. A disabled button looks like the others, as the
    # original's does (it adds no disabled style): it simply does not click.
    class Style < Poetry::Core::Style
      base "relative flex cursor-pointer items-center justify-center overflow-hidden rounded-lg border-2 bg-background px-4 py-2 " \
           "text-center text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-ring"

      element :label, "relative z-10"
      element :layer, "pointer-events-none absolute inset-0"
    end
  end
end
