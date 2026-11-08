# frozen_string_literal: true

module Community
  module MagicuiConfetti
    # Style dictionary for the confetti: a load box positions the canvas
    # that fills it (the item's css pins the canvas there) and lets its
    # content lay out as if the effect's wrapper were not there; a click
    # wrapper hugs its control.
    class Style < Poetry::Core::Style
      element :load, "relative isolate"
      element :click, "inline-flex"
      element :load_effect, "contents"
      element :click_effect, "inline-flex"
    end
  end
end
