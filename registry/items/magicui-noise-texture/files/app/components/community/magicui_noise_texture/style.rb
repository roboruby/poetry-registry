# frozen_string_literal: true

module Community
  module MagicuiNoiseTexture
    # Style dictionary: a full-bleed, inert layer, stronger in dark mode.
    class Style < Poetry::Core::Style
      base "pointer-events-none absolute inset-0 z-0 size-full select-none opacity-50 dark:opacity-75"
    end
  end
end
