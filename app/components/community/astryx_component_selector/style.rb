# frozen_string_literal: true

module Community
  module AstryxComponentSelector
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the trigger's box in its three looks, its
    # focus, hover, press, status and disabled states, the popup's surface,
    # the search row and the rows (stacked or inline, with end content),
    # the chosen row in the trigger as a stacked or inline row, and the
    # seats for host markup: icons, a row's own content and the value.
    class Style < Poetry::Core::Style
      base "astryx-component-selector"

      element :box, "astryx-component-selector-box"
      element :start, ""
      element :trigger, ""
      element :value_icon, ""
      element :value_text, ""
      element :value_label, ""
      element :value_description, ""
      element :value_content, ""
      element :value, ""
      element :clear, ""
      element :status, ""
      element :chevron, ""
      element :panel, ""
      element :search_row, ""
      element :search_field, ""
      element :search_icon, ""
      element :search, ""
      element :search_clear, ""
      element :list, ""
      element :empty, ""
      element :section, ""
      element :heading, ""
      element :option, ""
      element :option_content, ""
      element :option_icon, ""
      element :option_text, ""
      element :option_label, ""
      element :option_description, ""
      element :option_end, ""
      element :row_content, ""
      element :option_value, ""
      element :mark, ""
      element :live, ""
      element :glyph_template, ""
    end
  end
end
