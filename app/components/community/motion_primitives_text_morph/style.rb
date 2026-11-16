# frozen_string_literal: true

module Community
  module MotionPrimitivesTextMorph
    # The text morph's classes: the root holds the letters that fade out in
    # place, each letter its own box so it can move.
    class Style < Poetry::Core::Style
      base "relative"

      element :reader, "sr-only"
      element :char, "inline-block"
    end
  end
end
