# frozen_string_literal: true

module Community
  module AstryxComponentOverlay
    # The container and its scrim. Every state is a data attribute on the
    # container (reveal, position, align, scrim), read by the item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-overlay"

      element :scrim, "astryx-component-overlay-scrim"
    end
  end
end
