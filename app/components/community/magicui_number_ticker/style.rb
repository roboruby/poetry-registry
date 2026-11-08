# frozen_string_literal: true

module Community
  module MagicuiNumberTicker
    # Style dictionary for the ticker: tracked-out tabular figures in the
    # foreground colour.
    class Style < Poetry::Core::Style
      base "inline-block tracking-wider tabular-nums text-foreground"
    end
  end
end
