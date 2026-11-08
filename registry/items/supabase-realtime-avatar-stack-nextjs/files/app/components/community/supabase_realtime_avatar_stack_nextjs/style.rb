# frozen_string_literal: true

module Community
  module SupabaseRealtimeAvatarStackNextjs
    # Style dictionary: the original's -space-x-4/-space-y-4 overlap on the
    # stack's one axis (vertical is a row, horizontal a column, as the
    # original names them), and a lifted avatar on hover and focus.
    class Style < Poetry::Core::Style
      base "inline-flex"

      element :list_vertical, "flex flex-row -space-x-4"
      element :list_horizontal, "flex flex-col -space-y-4"
      element :avatar, "relative inline-flex rounded-full outline-none hover:z-10 focus-visible:z-10 " \
                       "focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2 " \
                       "focus-visible:ring-offset-background"
    end
  end
end
