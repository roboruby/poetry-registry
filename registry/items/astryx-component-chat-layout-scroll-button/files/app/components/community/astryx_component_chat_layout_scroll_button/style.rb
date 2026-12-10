# frozen_string_literal: true

module Community
  module AstryxComponentChatLayoutScrollButton
    # The classes the item's stylesheet reads. The root carries the button
    # and icon restyles' scopes, so the button inside wears the original's
    # ghost button and the chevron its 1.5 stroke; the pill, its states and
    # the button's round shape and padding are in the item's stylesheet.
    class Style < Poetry::Core::Style
      base "astryx-component-button astryx-component-icon"

      element :pill, ""
      element :icon, "astryx-component-icon-md"
      element :label, ""
      element :name, "sr-only"
    end
  end
end
