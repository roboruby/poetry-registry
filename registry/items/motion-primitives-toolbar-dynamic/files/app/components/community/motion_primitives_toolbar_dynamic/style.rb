# frozen_string_literal: true

module Community
  module MotionPrimitivesToolbarDynamic
    # Style dictionary: a bordered bar 98px wide folded and 300px open, the
    # width eased by a short transition that stops under reduced motion.
    class Style < Poetry::Core::Style
      base "group relative inline-block"

      element :bar, "rounded-xl border bg-background"
      element :inner, "w-24.5 overflow-hidden p-2 transition-[width] duration-200 ease-out motion-reduce:transition-none " \
                      "group-data-[open]:w-75"
      element :row, "flex gap-2"
      element :field, "relative w-full min-w-0"
    end
  end
end
