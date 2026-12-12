# frozen_string_literal: true

module Community
  module AstryxComponentTransferListSelector
    # The class the item's stylesheet reads: the field's width, and inside
    # the panel (which Poetry moves to body while open, so its rules read
    # the parts' slots) the column of the list over the footer.
    class Style < Poetry::Core::Style
      base "astryx-component-transfer-list-selector"

      element :surface, ""
      element :fieldset, ""
      element :footer, ""
      element :values, ""
    end
  end
end
