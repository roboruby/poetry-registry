# frozen_string_literal: true

module Community
  module AstryxComponentTokenizer
    # The tokenizer's dictionary: the control's and the box's scope
    # classes; every part's look sits in the item's stylesheet, keyed on
    # its slot.
    class Style < Poetry::Core::Style
      base "astryx-component-tokenizer"

      element :box, "astryx-component-tokenizer-box"
      element :start, ""
      element :more, ""
      element :input, ""
      element :end, ""
      element :end_content, ""
      element :clear, ""
      element :status, ""
      element :values, ""
      element :template, ""
      element :menu, ""
      element :list, ""
      element :empty, ""
      element :option, ""
      element :create, ""
      element :item, ""
      element :item_start, ""
      element :item_text, ""
      element :item_label, ""
      element :item_description, ""
    end
  end
end
