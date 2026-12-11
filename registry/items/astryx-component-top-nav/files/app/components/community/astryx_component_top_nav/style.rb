# frozen_string_literal: true

module Community
  module AstryxComponentTopNav
    # The class the bar's stylesheet reads: the regions' flex layout, the
    # heading's grid and type, and the items' rest, hover, press, selected,
    # disabled and focus looks are rules on this class and the data-slot
    # and data attributes inside it. The heading menu's chevron is styled
    # by its class, since its data-slot is the dropdown's trigger, and the
    # menu's panel by its classes, since it moves to body while open.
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
      element :heading_row, ""
      element :heading_chevron, "astryx-component-top-nav-heading-chevron"
      element :heading_chevron_glyph, "astryx-component-top-nav-heading-chevron-glyph"
      element :menu, "astryx-component-top-nav-menu"
      element :menu_sm, "astryx-component-top-nav-menu-sm"
      element :menu_md, "astryx-component-top-nav-menu-md"
      element :menu_lg, "astryx-component-top-nav-menu-lg"
      element :item, ""
    end
  end
end
