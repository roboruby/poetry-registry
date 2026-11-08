# frozen_string_literal: true

module Community
  module MagicuiSafari
    # Style dictionary for the window: chrome in the theme's border color, the
    # tab bar on its background, icons and the address in muted text.
    class Style < Poetry::Core::Style
      base "relative inline-block w-full align-middle leading-none"

      element :screen, "pointer-events-none absolute z-0 overflow-hidden"
      element :media, "block size-full object-cover"
      element :image, "block size-full object-cover object-top"
      element :svg, "absolute inset-0 z-10 size-full"
      element :frame, "fill-border"
      element :bar, "fill-background"
      element :icon, "fill-muted-foreground"
      element :url, "fill-muted-foreground"
    end
  end
end
