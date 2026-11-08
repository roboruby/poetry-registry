# frozen_string_literal: true

module Community
  module MotionPrimitivesAccordion
    # Style dictionary for the accordion. The theme owns the sections'
    # dividers, the trigger's type and padding and the panel's height
    # keyframes; the fade, the scale and the chevron's direction ride
    # this item's stylesheet, keyed on data-slot.
    class Style < Poetry::Core::Style
      base "relative w-full"

      element :accordion, "w-full"
      element :item, ""
    end
  end
end
