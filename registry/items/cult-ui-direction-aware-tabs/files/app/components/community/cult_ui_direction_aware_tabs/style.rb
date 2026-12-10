# frozen_string_literal: true

module Community
  module CultUiDirectionAwareTabs
    # The direction aware tabs' classes: a full-width grid that clips the
    # panels passing through it, the pill's default radius, and the bubble
    # laid over its tab. The pill, the triggers, the colours and the motion
    # are the item's stylesheet, over Poetry's Tabs.
    class Style < Poetry::Core::Style
      base "cult-ui-direction-aware-tabs relative grid w-full min-w-0 grid-cols-1 overflow-clip"

      element :rounded, "rounded-full"
      element :bubble, "pointer-events-none absolute inset-0 z-10 border mix-blend-difference"
    end
  end
end
