# frozen_string_literal: true

module Community
  module MagicuiParticles
    # Style dictionary for the particles: a region as large as its parent
    # in the text color that never takes pointer events, and a canvas laid
    # over all of it.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 text-foreground"

      element :canvas, "pointer-events-none absolute inset-0 size-full"
    end
  end
end
