# frozen_string_literal: true

module Community
  module AstryxComponentInputGroup
    # The row's class scopes the item's stylesheet, which holds the look in
    # the base layer: the row's height by size, the joins between its
    # members, the text cell, the status borders and the disabled dimming.
    class Style < Poetry::Core::Style
      base "astryx-component-input-group"

      element :text, "astryx-component-input-group-text"
      element :input_label, ""
    end
  end
end
