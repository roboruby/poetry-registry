# frozen_string_literal: true

module Community
  module AstryxComponentFormLayout
    # The container carries no classes: the item's stylesheet lays it out
    # by its data-direction, in the base layer, so a host's utilities on
    # the root (a gap, a width) win over it, and reaches poetry_field's
    # parts in the horizontal_labels layout.
    class Style < Poetry::Core::Style
      variant :direction, vertical: "", horizontal: "", horizontal_labels: ""
    end
  end
end
