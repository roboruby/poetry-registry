# frozen_string_literal: true

module Community
  module MagicuiFloating3dParticles
    # Style dictionary for the particle field: a region as large as its
    # parent that never takes pointer events, and a canvas laid over all of it.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 size-full"

      element :canvas, "pointer-events-none absolute inset-0 size-full"
    end
  end
end
