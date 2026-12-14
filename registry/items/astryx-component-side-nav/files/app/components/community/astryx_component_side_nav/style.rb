# frozen_string_literal: true

module Community
  module AstryxComponentSideNav
    # The classes the item's stylesheet reads: the column, its zones, the
    # sections, the rows and their states, the rail and the heading are
    # rules on these classes and the data attributes beside them. A row is
    # styled by its class, since a rail row's data-slot is the tooltip's.
    # The root also carries the button and icon restyles' classes,
    # so the collapse button and the host's icon buttons take the
    # original's look.
    class Style < Poetry::Core::Style
      base "astryx-component-side-nav astryx-component-button astryx-component-icon"

      element :sticky_top, "astryx-component-side-nav-sticky-top"
      element :header, "astryx-component-side-nav-header"
      element :top, "astryx-component-side-nav-top"
      element :content, "astryx-component-side-nav-content"
      element :sticky_bottom, "astryx-component-side-nav-sticky-bottom"
      element :footer, "astryx-component-side-nav-footer"
      element :footer_icons, "astryx-component-side-nav-footer-icons"

      element :section, "astryx-component-side-nav-section"
      element :section_header, "astryx-component-side-nav-section-header"
      element :section_titles, "astryx-component-side-nav-section-titles"
      element :section_title, "astryx-component-side-nav-section-title"
      element :section_subtitle, "astryx-component-side-nav-section-subtitle"
      element :section_end, "astryx-component-side-nav-section-end"
      element :section_items, "astryx-component-side-nav-section-items"

      element :item, "astryx-component-side-nav-item"
      element :row, "astryx-component-side-nav-row"
      element :primary, "astryx-component-side-nav-primary"
      element :toggle, "astryx-component-side-nav-toggle"
      element :actions, "astryx-component-side-nav-actions"
      element :icon, "astryx-component-side-nav-icon"
      element :icon_box, "astryx-component-side-nav-icon"
      element :label, "astryx-component-side-nav-label"
      element :end, "astryx-component-side-nav-end"
      element :chevron, "astryx-component-side-nav-chevron"
      element :group, "astryx-component-side-nav-group"
      element :group_inner, "astryx-component-side-nav-group-inner"
      element :flyout, "astryx-component-side-nav-flyout"
      element :flyout_trigger, "astryx-component-side-nav-flyout-trigger"
      element :flyout_header, "astryx-component-side-nav-flyout-header"

      element :heading, "astryx-component-side-nav-heading"
      element :heading_group, "astryx-component-side-nav-heading astryx-component-side-nav-heading-group"
      element :heading_link, "astryx-component-side-nav-heading-link"
      element :heading_icon, "astryx-component-side-nav-heading-icon"
      element :heading_glyph, "astryx-component-side-nav-heading-glyph"
      element :nav_icon, "astryx-component-side-nav-nav-icon"
      element :nav_icon_glyph, "astryx-component-side-nav-nav-icon-glyph"
      element :heading_text, "astryx-component-side-nav-heading-text"
      element :heading_super, "astryx-component-side-nav-heading-super"
      element :heading_row, "astryx-component-side-nav-heading-row"
      element :heading_main, "astryx-component-side-nav-heading-main"
      element :heading_sub, "astryx-component-side-nav-heading-sub"
      element :heading_chevron, "astryx-component-side-nav-heading-chevron"
      element :heading_chevron_glyph, "astryx-component-side-nav-heading-chevron-glyph"
      element :heading_end, "astryx-component-side-nav-heading-end"
      element :heading_icon_link, "astryx-component-side-nav-heading-icon-link"
      element :heading_title, "astryx-component-side-nav-heading-main astryx-component-side-nav-heading-title"
      element :heading_trigger, "astryx-component-side-nav-heading-trigger"
      element :menu, "astryx-component-side-nav-menu"
      element :menu_sm, "astryx-component-side-nav-menu-sm"
      element :menu_md, "astryx-component-side-nav-menu-md"
      element :menu_lg, "astryx-component-side-nav-menu-lg"

      element :collapse_button, "astryx-component-side-nav-collapse-button"
      element :collapse_chevron, "astryx-component-side-nav-collapse-chevron"
      element :resize_handle, "astryx-component-side-nav-resize-handle"
    end
  end
end
