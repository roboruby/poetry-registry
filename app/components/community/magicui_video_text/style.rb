# frozen_string_literal: true

module Community
  module MagicuiVideoText
    # Style dictionary: a full-size root, a centered masked layer, the video
    # covering it.
    class Style < Poetry::Core::Style
      base "relative size-full"

      element :mask, "absolute inset-0 flex items-center justify-center"
      element :video, "h-full w-full object-cover"
    end
  end
end
