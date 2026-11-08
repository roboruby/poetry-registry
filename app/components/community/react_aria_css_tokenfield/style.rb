# frozen_string_literal: true

module Community
  module ReactAriaCssTokenfield
    # Style dictionary for the token field: a full-width column, an inset
    # typing surface that wraps and keeps its spaces, and pill tokens. The
    # surface's border, shadow, focus outline and the token colours are
    # the item's stylesheet, keyed on the data-slot names, so tokens the
    # controller builds look the same.
    class Style < Poetry::Core::Style
      base "flex w-full min-w-0 flex-col"

      element :input, "block w-full min-w-0 cursor-text whitespace-pre-wrap break-words text-sm text-foreground"
      element :token, "cursor-default whitespace-nowrap"
    end
  end
end
