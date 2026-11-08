# frozen_string_literal: true

module Community
  module MotionPrimitivesCursor
    # Style dictionary: a fixed, click-through layer above the page,
    # centred on --cursor-x and --cursor-y (the translate rule and the
    # presence states live in the item's css), never shown without a fine,
    # hovering pointer.
    class Style < Poetry::Core::Style
      base "pointer-events-none fixed top-0 left-0 z-50 community-motion-primitives-cursor"

      element :content, "community-motion-primitives-cursor-content"
    end
  end
end
