# frozen_string_literal: true

module Community
  module DiceuiColorSwatch
    # Style dictionary for the swatch: a bordered, padded-clip square in
    # three sizes, dimmed and inert when disabled.
    class Style < Poetry::Core::Style
      base "box-border rounded-sm border bg-clip-padding shadow-xs data-disabled:pointer-events-none data-disabled:opacity-50"

      variant :size, {
        default: "size-8",
        sm: "size-6",
        lg: "size-12"
      }
    end
  end
end
