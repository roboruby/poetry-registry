# frozen_string_literal: true

module Community
  module AstryxComponentClickableCard
    # The root wraps Poetry's card, so it carries the card restyle's class;
    # the card inside is the surface the item's stylesheet dresses. A width,
    # a height or a maximum width is a class the host puts on the root.
    class Style < Poetry::Core::Style
      base "astryx-component-card astryx-component-clickable-card block min-w-0"

      element :card, "astryx-component-clickable-card-surface h-full w-full min-w-0"
      element :cover, "astryx-component-clickable-card-cover"
    end
  end
end
