# frozen_string_literal: true

module Community
  module AstryxComponentDateTimeInput
    # The control's class scopes the item's stylesheet: the wrapping row
    # of the two boxes, the busy look, and the rejection's message shown
    # under the row in place of the host's status.
    class Style < Poetry::Core::Style
      base "astryx-component-date-time-input"

      element :row, "astryx-component-date-time-input-row"
      element :name, ""
      element :time_name, ""
      element :value, ""
      element :entry_message, ""
    end
  end
end
