# frozen_string_literal: true

module Community
  module AstryxComponentMultiSelector
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the trigger's box in its three looks, its
    # focus, hover, press, status and disabled states, the popup's surface,
    # the search row and the rows. The badge restyle's class dresses the
    # trigger's badges.
    class Style < Poetry::Core::Style
      base "astryx-component-multi-selector astryx-component-badge"

      element :box, "astryx-component-multi-selector-box"
      element :start, ""
      element :trigger, ""
      element :value, ""
      element :value_text, ""
      element :badges, ""
      element :badge, ""
      element :values, ""
      element :clear, ""
      element :status, ""
      element :chevron, ""
      element :panel, ""
      element :search_row, ""
      element :search_field, ""
      element :search_icon, ""
      element :search, ""
      element :search_clear, ""
      element :scroller, ""
      element :list, ""
      element :empty, ""
      element :section, ""
      element :heading, ""
      element :option, ""
      element :indicator, ""
      element :option_content, ""
      element :option_icon, ""
      element :option_text, ""
      element :option_label, ""
      element :option_description, ""
      element :row_template, ""
      element :live, ""
    end
  end
end
