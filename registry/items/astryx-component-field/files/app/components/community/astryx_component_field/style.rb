# frozen_string_literal: true

module Community
  module AstryxComponentField
    # The root's class scopes the item's stylesheet, which holds the look in
    # the base layer: the column and its 4px gap, the label's type, the
    # mark, the description, the attached column and the hidden label.
    class Style < Poetry::Core::Style
      base "astryx-component-field"

      element :label, "astryx-component-field-label"
      element :label_row, ""
      element :mark, ""
      element :description, ""
      element :control, ""
      element :message, ""
      element :status_template, ""
    end
  end
end
