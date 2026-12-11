# frozen_string_literal: true

module Community
  module CultUiFlutedGlass
    # Style dictionary for the glass: a box that isolates its layers and
    # clips them to its corners (16:9 across its width unless class:
    # sizes it), the image fitted by its data-fit and faded out once the
    # shader has drawn over it (it stays in the accessibility tree), and
    # the canvas over the whole box.
    class Style < Poetry::Core::Style
      base "group/cult-ui-fluted-glass relative isolate block aspect-video w-full overflow-hidden"

      element :image, "pointer-events-none absolute inset-0 size-full max-w-none object-cover " \
                      "data-[fit=contain]:object-contain data-[fit=none]:object-none " \
                      "group-data-drawn/cult-ui-fluted-glass:opacity-0"
      element :canvas, "pointer-events-none absolute inset-0 block size-full"
    end
  end
end
