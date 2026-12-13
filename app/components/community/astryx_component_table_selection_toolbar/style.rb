# frozen_string_literal: true

module Community
  module AstryxComponentTableSelectionToolbar
    # The wrapper carries the button restyle's scope class, so the clear
    # button and the host's actions inside wear the original's button look.
    # The count is body text; the status line is visually hidden.
    class Style < Poetry::Core::Style
      base "astryx-component-button block w-full min-w-0"

      element :bar, ""
      element :count, "text-sm text-foreground"
      element :status, "sr-only"
    end
  end
end
