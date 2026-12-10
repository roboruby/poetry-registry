# frozen_string_literal: true

module Community
  module AstryxComponentTheme
    # The wrapper lays out as its children (display: contents) and paints
    # its text in the theme's foreground, as the original's does. dark
    # gives the subtree Poetry's dark tokens and color-scheme; light gives
    # it a light color-scheme, so the theme's pairs take their light value.
    class Style < Poetry::Core::Style
      base "contents text-foreground"

      variant :mode, system: "", light: "scheme-light", dark: "dark"
    end
  end
end
