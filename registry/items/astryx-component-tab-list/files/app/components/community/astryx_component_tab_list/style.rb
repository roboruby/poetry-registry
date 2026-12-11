# frozen_string_literal: true

module Community
  module AstryxComponentTabList
    # The class the strip's stylesheet reads: the row and its divider, the
    # scrolling strip with its edge fades and arrows, the tabs with their
    # hover layer, label, icons, end content and selected indicator are
    # rules on this class and the data-slot and data attributes inside it.
    # The menu's trigger is styled by its class, since its data-slot is the
    # dropdown's, and the menu's panel and rows by theirs, since the panel
    # moves to body while open.
    class Style < Poetry::Core::Style
      base "astryx-component-tab-list"

      element :strip, ""
      element :scroll_start, ""
      element :scroll_end, ""
      element :tab, ""
      element :tab_hover, ""
      element :tab_icon, ""
      element :tab_label, ""
      element :tab_label_text, ""
      element :tab_label_sizer, ""
      element :tab_end, ""
      element :tab_indicator, ""
      element :menu_trigger, "astryx-component-tab-list-menu-trigger"
      element :menu_chevron, ""
      element :menu_panel, "astryx-component-tab-list-menu"
      element :menu_option, ""
      element :menu_icon, ""
      element :menu_check, ""
    end
  end
end
