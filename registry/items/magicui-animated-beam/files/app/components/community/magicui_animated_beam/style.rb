# frozen_string_literal: true

module Community
  module MagicuiAnimatedBeam
    # Style dictionary for the beam: an svg laid over its positioned
    # container that never takes pointer events, and the faint line in the
    # muted foreground color. The light's travel lives in the item's
    # stylesheet.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 size-full transform-gpu"

      element :path, "stroke-muted-foreground"
    end
  end
end
