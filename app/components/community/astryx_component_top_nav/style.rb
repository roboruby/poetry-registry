# frozen_string_literal: true

module Community
  module AstryxComponentTopNav
    # The class the bar's stylesheet reads: the regions' flex layout, the
    # heading's grid and type, and the items' rest, hover, press, selected,
    # disabled and focus looks are rules on this class and the data-slot
    # and data attributes inside it.
    class Style < Poetry::Core::Style
      base "astryx-component-top-nav"

      element :left, ""
      element :heading, ""
      element :start, ""
      element :center, ""
      element :end, ""
      element :heading_content, ""
      element :heading_logo, ""
      element :heading_text, ""
      element :heading_superheading, ""
      element :heading_title, ""
      element :heading_subheading, ""
      element :item, ""
    end
  end
end
