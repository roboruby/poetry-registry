# frozen_string_literal: true

module Community
  module MotionPrimitivesScrollProgress
    # The bar: four pixels tall, filled from one colour variable.
    class Style < Poetry::Core::Style
      base "h-1 bg-(--mpsp-color)"
      element :bar, "h-1 bg-(--mpsp-color)"
    end
  end
end
