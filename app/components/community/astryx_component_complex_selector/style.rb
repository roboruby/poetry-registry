# frozen_string_literal: true

module Community
  module AstryxComponentComplexSelector
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, its focus, hover,
    # press and disabled looks by variant and size, the trigger covering
    # the box, the icons, and the panel's height cap.
    class Style < Poetry::Core::Style
      base "astryx-component-complex-selector"

      element :box, "astryx-component-complex-selector-box"
      element :start, ""
      element :trigger, ""
      element :text, ""
      element :spinner, ""
      element :status, ""
      element :chevron, ""
      element :input, ""
      element :panel, "astryx-component-complex-selector-panel"
    end
  end
end
