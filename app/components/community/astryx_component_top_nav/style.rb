# frozen_string_literal: true

module Community
  module AstryxComponentTopNav
    # The class the bar's stylesheet reads: the regions' flex layout, the
    # heading's grid and type, and the items' rest, hover, press, selected,
    # disabled and focus looks are rules on this class and the data-slot
    # and data attributes inside it. The heading menu's chevron and the
    # menus' triggers are styled by their classes, since their data-slot is
    # the dropdown's or the popover's trigger, and the menus' panels by
    # their classes, since they move to body while open.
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
      element :heading_end, ""
      element :heading_chevron, "astryx-component-top-nav-heading-chevron"
      element :heading_chevron_glyph, "astryx-component-top-nav-heading-chevron-glyph"
      element :menu, "astryx-component-top-nav-menu"
      element :menu_sm, "astryx-component-top-nav-menu-sm"
      element :menu_md, "astryx-component-top-nav-menu-md"
      element :menu_lg, "astryx-component-top-nav-menu-lg"
      element :item, ""
      element :trigger, "astryx-component-top-nav-trigger"
      element :trigger_chevron, "astryx-component-top-nav-trigger-chevron"
      element :dropdown, ""
      element :dropdown_panel, "astryx-component-top-nav-dropdown-panel"
      element :dropdown_tile, ""
      element :dropdown_icon, "astryx-component-top-nav-dropdown-icon"
      element :dropdown_text, ""
      element :dropdown_title, ""
      element :dropdown_description, ""
      element :mega_menu, ""
      element :mega_panel, "astryx-component-top-nav-mega-panel"
      element :mega_content, ""
      element :mega_items, ""
      element :mega_featured, ""
      element :mega_item, ""
      element :mega_tile, ""
      element :mega_icon, "astryx-component-top-nav-mega-icon"
      element :mega_text, ""
      element :mega_title, ""
      element :mega_description, ""
      element :featured_card, ""
      element :featured_image, ""
      element :featured_body, ""
      element :featured_title, ""
      element :featured_description, ""
      element :featured_link, ""
      element :featured_arrow, ""
    end
  end
end
