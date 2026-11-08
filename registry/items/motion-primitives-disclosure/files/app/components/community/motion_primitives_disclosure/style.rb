# frozen_string_literal: true

module Community
  module MotionPrimitivesDisclosure
    # Style dictionary for the disclosure: a trigger button with no chrome
    # of its own, and the panel's height and opacity easing together.
    class Style < Poetry::Core::Style
      element :trigger, "block cursor-pointer rounded-sm text-left outline-none " \
                        "focus-visible:ring-[3px] focus-visible:ring-ring/50"
      element :content, "h-(--collapsible-panel-height) overflow-hidden opacity-100 " \
                        "transition-[height,opacity,translate,filter] duration-300 ease-out " \
                        "data-starting-style:h-0 data-starting-style:opacity-0 " \
                        "data-ending-style:h-0 data-ending-style:opacity-0 motion-reduce:transition-none"
    end
  end
end
