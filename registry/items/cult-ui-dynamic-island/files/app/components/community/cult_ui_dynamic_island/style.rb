# frozen_string_literal: true

module Community
  module CultUiDynamicIsland
    # Style dictionary: the original's container centres the island at its
    # bottom edge, and the island is a centred block whose content reads as
    # on a dark surface (the dark class makes tokens inside resolve dark).
    # Its colours, its sizes, its springs and the entrances are in the
    # item's stylesheet, keyed by slot and size.
    class Style < Poetry::Core::Style
      base "z-10 flex h-full w-full items-end justify-center"

      element :island, "dark mx-auto text-center hover:shadow-md"
    end
  end
end
