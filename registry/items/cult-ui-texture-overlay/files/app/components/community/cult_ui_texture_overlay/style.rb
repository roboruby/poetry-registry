# frozen_string_literal: true

module Community
  module CultUiTextureOverlay
    # Style dictionary for the overlay: a layer over its parent that takes
    # no pointer events. The patterns are in the item's stylesheet, keyed by
    # the data-texture the layer carries.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0"
    end
  end
end
