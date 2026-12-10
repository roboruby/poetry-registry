# frozen_string_literal: true

module Community
  module AstryxComponentAvatarGroup
    # The group's class scopes the item's stylesheet: the overlap and the
    # start padding by size, and the overflow indicator's circle, pill and
    # button states.
    class Style < Poetry::Core::Style
      base "astryx-component-avatar-group"

      element :overflow, "astryx-component-avatar-group-overflow"
    end
  end
end
