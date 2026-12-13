# frozen_string_literal: true

module Community
  module KiboUiAvatarStack
    # Style dictionary for the avatar stack. The row overlaps its avatars by
    # a quarter of the base spacing step; animate: lets the overlap close on
    # hover and glides every box over. An item is a round box of the size
    # custom property, and its avatar fills it.
    class Style < Poetry::Core::Style
      base "flex items-center -space-x-1"

      variant :animate, { true => "hover:space-x-0 [&>*]:transition-all", false => "" }

      element :item, "size-(--kibo-ui-avatar-stack-size) shrink-0 overflow-hidden rounded-full " \
                     "[&_[data-slot=avatar]]:size-full"
    end
  end
end
