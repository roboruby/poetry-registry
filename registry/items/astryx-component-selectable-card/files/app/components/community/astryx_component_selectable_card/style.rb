# frozen_string_literal: true

module Community
  module AstryxComponentSelectableCard
    # The root wraps Poetry's card, so it carries the card restyle's class;
    # the card inside is the surface the item's stylesheet dresses. A width,
    # a height or a maximum width is a class the host puts on the root.
    class Style < Poetry::Core::Style
      base "astryx-component-card astryx-component-selectable-card block min-w-0"

      element :card, "astryx-component-selectable-card-surface h-full w-full min-w-0"
      element :input, "astryx-component-selectable-card-input"
    end
  end
end
