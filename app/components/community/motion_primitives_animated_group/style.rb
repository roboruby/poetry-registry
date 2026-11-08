# frozen_string_literal: true

module Community
  module MotionPrimitivesAnimatedGroup
    # Style dictionary: the group and its items carry no chrome of their
    # own, so a host's classes lay them out.
    class Style < Poetry::Core::Style
      base ""

      element :item, ""
    end
  end
end
