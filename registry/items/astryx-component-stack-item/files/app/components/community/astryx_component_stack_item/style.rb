# frozen_string_literal: true

module Community
  module AstryxComponentStackItem
    # The item carries its size as a variant; what the size, the cross
    # alignment and the scroll do is the item's stylesheet, in the base
    # layer, so a host's utilities on the element win.
    class Style < Poetry::Core::Style
      variant :size, static: "box-border", fill: "box-border"
    end
  end
end
