# frozen_string_literal: true

module Community
  module CultUiMacScreen
    # Style dictionary: the picture sizes the box, the screen sits over it
    # at percentages of that box.
    class Style < Poetry::Core::Style
      base "relative inline-block"

      element :frame, "w-full max-w-lg"
      element :display, "absolute top-[22.27%] left-[35.6%] h-[37.89%] w-[28.79%] overflow-hidden rounded-[2.5%]"
      element :image, "h-full w-full object-cover"
    end
  end
end
