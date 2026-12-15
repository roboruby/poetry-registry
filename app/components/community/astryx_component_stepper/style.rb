# frozen_string_literal: true

module Community
  module AstryxComponentStepper
    # The class the stepper's stylesheet reads: the layouts, the bars and
    # connectors with their fill, the indicators, the labels and the narrow
    # form are rules on this class and the data attributes beside it. The
    # summary row carries the button and icon restyles' scopes, so its
    # Previous and Next take the original's ghost buttons and chevrons.
    class Style < Poetry::Core::Style
      base "astryx-component-stepper"

      element :list, ""
      element :step, ""
      element :bar, ""
      element :connector, ""
      element :body, ""
      element :target, ""
      element :row, ""
      element :line, ""
      element :labels, ""
      element :track, ""
      element :rail, ""
      element :indicator, ""
      element :label, ""
      element :status_text, ""
      element :optional, ""
      element :description_row, ""
      element :description, ""
      element :content, ""
      element :content_wrap, ""
      element :compact_track, ""
      element :name, ""
      element :summary, "astryx-component-button astryx-component-icon"
      element :summary_body, ""
      element :summary_entry, ""
      element :chevron, "astryx-component-icon-sm rtl:-scale-x-100"
      element :parts, ""
    end
  end
end
