# frozen_string_literal: true

module Community
  module AstryxComponentTransferList
    # The class the item's stylesheet reads: the panels, their headers and
    # bodies, the group headings and the empty text are rules on this class
    # and the slots beside it. The root also wears the button and icon
    # restyles' scopes, so the row buttons take the original's ghost square
    # and its 1.5 stroke.
    class Style < Poetry::Core::Style
      base "astryx-component-transfer-list astryx-component-button astryx-component-icon"

      element :heading, ""
      element :controls, ""
      element :panels, ""
      element :panel, ""
      element :panel_header, ""
      element :panel_body, ""
      element :rows, ""
      element :group, ""
      element :empty, ""
      element :values, ""
      element :live, "sr-only"
    end
  end
end
