# frozen_string_literal: true

module Community
  module CultUiBorderBeamButton
    # Style dictionary for the button. The wrapper shrinks to the button;
    # the beam's layers, colours and motion are in the item's stylesheet,
    # which reads the wrapper's state.
    class Style < Poetry::Core::Style
      base "relative inline-flex w-fit min-w-0 flex-col items-stretch leading-none"

      # The button: Poetry's own look in the theme, the beam inside it.
      element :button, ""
      # An icon-only button keeps its icon on one line, centred.
      element :button_icon, "!leading-none [&_svg]:block [&_svg]:shrink-0"

      # The beam's frame and bloom, placed and painted by the stylesheet.
      element :beam, "pointer-events-none"
      element :bloom, "pointer-events-none"
    end
  end
end
