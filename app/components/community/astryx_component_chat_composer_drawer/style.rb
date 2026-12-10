# frozen_string_literal: true

module Community
  module AstryxComponentChatComposerDrawer
    # The drawer's classes: a column tucked under the composer's body. Its
    # surface, corners, tuck, toggle row, handle and fades are in the item's
    # stylesheet. The root carries the badge restyle's scope, so the count
    # in the collapsed summary is the original's badge.
    class Style < Poetry::Core::Style
      base "astryx-component-badge"

      element :toggle, ""
      element :summary, ""
      element :count, "astryx-component-badge-label"
      element :summary_label, ""
      element :handle, ""
      element :content_grid, ""
      element :content, ""
    end
  end
end
