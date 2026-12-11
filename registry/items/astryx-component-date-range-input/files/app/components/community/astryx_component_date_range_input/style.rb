# frozen_string_literal: true

module Community
  module AstryxComponentDateRangeInput
    # The control's class scopes the item's stylesheet, which holds the
    # look in the base layer: the box and its edge, focus, hover, status
    # and disabled looks, the calendar button, the trigger and the end
    # controls, and in the panel the presets, the header, the months and
    # the hover preview. The panel's class narrows Poetry's popover to its
    # own width.
    class Style < Poetry::Core::Style
      base "astryx-component-date-range-input"

      element :box, "astryx-component-date-range-input-box"
      element :toggle, ""
      element :trigger, "astryx-component-date-range-input-trigger"
      element :spinner, ""
      element :clear, ""
      element :status, ""
      element :start_value, ""
      element :end_value, ""
      element :announcer, ""
      element :panel, "astryx-component-date-range-input-panel"
      element :scroller, ""
      element :layout, ""
      element :presets, ""
      element :preset, ""
      element :pane, ""
      element :header, ""
      element :caption, ""
      element :months, "astryx-component-date-range-input-months"
    end
  end
end
