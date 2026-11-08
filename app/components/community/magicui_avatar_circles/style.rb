# frozen_string_literal: true

module Community
  module MagicuiAvatarCircles
    # Style dictionary: the overlapping row, the bordered round avatars, and
    # the inverted overflow circle, all on theme tokens.
    class Style < Poetry::Core::Style
      base "z-10 flex -space-x-4 rtl:space-x-reverse"

      element :avatar, "size-10 rounded-full border-2 border-background"
      element :count, "flex size-10 items-center justify-center rounded-full border-2 border-background bg-foreground text-center text-xs font-medium text-background hover:bg-foreground/70"
    end
  end
end
