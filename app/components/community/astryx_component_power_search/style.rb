# frozen_string_literal: true

module Community
  module AstryxComponentPowerSearch
    # The power search's dictionary: the control's and the box's scope
    # classes; every part's look sits in the item's stylesheet, keyed on
    # its slot.
    class Style < Poetry::Core::Style
      base "astryx-component-power-search"

      element :box, "astryx-component-power-search-box"
      element :start, ""
      element :token_text, ""
      element :token_label, ""
      element :token_value, ""
      element :input, ""
      element :end, ""
      element :count, ""
      element :end_content, ""
      element :clear, ""
      element :status, ""
      element :value, ""
      element :templates, ""
      element :menu, ""
      element :list, ""
      element :empty, ""
      element :option, ""
      element :item, ""
      element :item_start, ""
      element :item_text, ""
      element :item_label, ""
      element :item_description, ""
      element :editor, ""
      element :editor_frame, ""
      element :editor_body, ""
      element :editor_row, ""
      element :cell, ""
      element :editor_footer, ""
      element :editor_start, ""
      element :editor_actions, ""
    end
  end
end
