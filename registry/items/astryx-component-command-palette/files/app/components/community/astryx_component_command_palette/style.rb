# frozen_string_literal: true

module Community
  module AstryxComponentCommandPalette
    # The root carries the item's class, and the panel its own (the dialog's
    # content_class when the palette is a dialog): the look of the panel,
    # the search row, the rows and the footer is in the item's stylesheet,
    # in the base layer, so a host's utilities on the panel still win.
    class Style < Poetry::Core::Style
      base "astryx-component-command-palette"

      element :panel, "astryx-component-command-palette-panel"
      element :body, ""
      element :input_end, ""
      element :footer, ""
      element :hint, ""
    end
  end
end
