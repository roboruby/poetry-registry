# frozen_string_literal: true

module Community
  module CultUiEdgeBlur
    # Style dictionary: the overlay pinned to an edge, and each blur layer
    # filling it.
    class Style < Poetry::Core::Style
      base "pointer-events-none fixed inset-x-0 isolate z-40"

      element :layer, "absolute inset-0"
    end
  end
end
