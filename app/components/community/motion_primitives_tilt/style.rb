# frozen_string_literal: true

module Community
  module MotionPrimitivesTilt
    # Style dictionary: a plain block; the item's stylesheet sets the lean's
    # perspective and direction on the tilt card inside.
    class Style < Poetry::Core::Style
      base "block"
    end
  end
end
