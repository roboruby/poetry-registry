# frozen_string_literal: true

module Community
  module AstryxComponentTypeahead
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status
    # and disabled looks, the token over the input, the end controls, the
    # popup's surface and the rows.
    class Style < Poetry::Core::Style
      base "astryx-component-typeahead"

      element :box, "astryx-component-typeahead-box"
      element :start, ""
      element :lane, ""
      element :input, ""
      element :end, ""
      element :clear, ""
      element :status, ""
      element :value, ""
      element :value_name, ""
      element :menu, ""
      element :list, ""
      element :empty, ""
      element :group, ""
      element :heading, ""
      element :option, ""
      element :item, ""
      element :item_start, ""
      element :item_text, ""
      element :item_label, ""
      element :item_description, ""
      element :check, ""
      element :live, ""
    end
  end
end
