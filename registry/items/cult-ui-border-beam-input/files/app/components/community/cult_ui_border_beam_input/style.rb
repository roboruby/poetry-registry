# frozen_string_literal: true

module Community
  module CultUiBorderBeamInput
    # Style dictionary for the input. The wrapper is a column flex shell, so
    # the beam's box is as wide as the control; the beam's layers, colours
    # and motion are in the item's stylesheet, which reads the wrapper's
    # state.
    class Style < Poetry::Core::Style
      base "relative flex w-full min-w-0 max-w-full flex-col items-stretch"

      # The input and the input group stretch to the wrapper.
      element :input, "self-stretch"
      element :group, "self-stretch"
      # The pill: fully rounded and a little taller.
      element :pill, "h-9 rounded-full has-[textarea]:rounded-md"

      # The beam's frame and bloom, placed and painted by the stylesheet.
      element :beam, "pointer-events-none"
      element :bloom, "pointer-events-none"
    end
  end
end
