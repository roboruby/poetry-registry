# frozen_string_literal: true

module Community
  module CultUiHaloTabs
    # The halo tabs' classes: a positioned, isolated box that holds Poetry's
    # tabs and the indicator over them. The list, the triggers and the
    # indicator's look are the item's stylesheet.
    class Style < Poetry::Core::Style
      base "cult-ui-halo-tabs relative isolate w-full min-w-0 max-w-full"

      element :indicator, "pointer-events-none absolute z-0"
      element :layer, "pointer-events-none absolute"
    end
  end
end
