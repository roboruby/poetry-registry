# frozen_string_literal: true

module Community
  module AstryxComponentSideNav
    # A side navigation column in five zones: a header and top content held
    # at the top, the navigation itself scrolling between, and a footer and
    # a row of footer icons held at the bottom. It is 260px wide and as tall
    # as its container, so a page puts it in a column of its own height.
    #
    # The block takes the navigation and builds its parts:
    # nav.section(title:) groups rows under a small muted title (hidden but
    # still naming the group with header_hidden: true); nav.item(label:,
    # icon:, href:, selected:) is one row, a link or a button, the current
    # page marked aria-current="page"; an item given a block holds the rows
    # in it as a nested group behind a disclosure (aria-expanded and
    # aria-controls), its rows indented one step per level; nav.heading
    # (heading:, href:, icon:) is the product's name for the header, its
    # superheading and subheading linking on their own with
    # superheading_href: and subheading_href:, and with a block it opens a
    # menu of its rows. The header, top content, footer and footer icons
    # are slots.
    #
    # collapsible: true adds a collapse button to the footer icons: it
    # narrows the column to a 48px rail of icons, where each row's name
    # shows in a tooltip, a row with nested rows opens them in a flyout
    # beside the rail, and rows without an icon step aside.
    # nav.collapse_button(label:, size:) { icon } puts one anywhere inside
    # the nav, and Component.collapse_button_options(controls:) gives
    # poetry_button the options of one anywhere on the page, which commands
    # the nav by its id.
    #
    # resizable: true (260px, 180 to 480) or { default_width:, min_width:,
    # max_width: } lays astryx_component_resize_handle over the column's
    # end edge: a drag, the arrows, Home and End size the column, and with
    # auto_save_id: the width is saved for the next visit. The handle is
    # hidden while the column is the rail, which stays 48px whatever width
    # the handle wrote; expanding brings that width back. In a collapsible
    # nav, Enter or a double-click on the handle, or a drag released under
    # 160px, narrows the column to the rail.
    #
    # Adapted from Astryx's SideNav (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/SideNav/
    # (SideNav.tsx, SideNavSection.tsx, SideNavItem.tsx, SideNavHeading.tsx,
    # SideNavCollapseButton.tsx) and NavItem/navItemStyles.stylex.ts at
    # v0.7.22. Its rail's clip motion and its mobile drawer and top bar
    # modes are not ported.
    #
    # @example Sections of rows under a heading, a footer section with its header hidden
    #   <%= astryx_component_side_nav do |nav| %>
    #     <% nav.with_header { nav.heading(heading: "My App", href: root_path) } %>
    #     <% nav.with_footer do %>
    #       <%= nav.section(title: "Support", header_hidden: true) do %>
    #         <%= nav.item(label: "Help & docs", icon: :"circle-question-mark", href: help_path) %>
    #       <% end %>
    #     <% end %>
    #     <%= nav.section(title: "Main") do %>
    #       <%= nav.item(label: "Dashboard", icon: :house, href: dashboard_path, selected: true) %>
    #       <%= nav.item(label: "Settings", icon: :settings) do %>
    #         <%= nav.item(label: "General", href: general_settings_path) %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    # @example A collapsible rail
    #   <%= astryx_component_side_nav(collapsible: true) do |nav| %>
    #     <%= nav.item(label: "Home", icon: :house, href: root_path, selected: true) %>
    #   <% end %>
    # @example A heading whose lines link on their own, and a named collapse button with its own icon
    #   <%= astryx_component_side_nav(collapsible: true, button: false) do |nav| %>
    #     <% nav.with_header do %>
    #       <%= nav.heading(heading: "Analytics", icon: :"layout-grid", href: root_path,
    #                       superheading: "Acme Corp", superheading_href: org_path,
    #                       subheading: "Production", subheading_href: environment_path) %>
    #     <% end %>
    #     <% nav.with_footer_icons do %>
    #       <%= nav.collapse_button(label: "Toggle navigation") { poetry_icon(name: :"panel-left") } %>
    #     <% end %>
    #     <%= nav.item(label: "Overview", icon: :house, href: root_path, selected: true) %>
    #   <% end %>
    # @example A collapse button in a top bar, outside the nav it drives
    #   <div class="astryx-component-button">
    #     <%= poetry_button(**Community::AstryxComponentSideNav::Component.collapse_button_options(controls: "app-nav")) do %>
    #       <%= poetry_icon(name: :"chevron-left", class: "astryx-component-side-nav-collapse-chevron") %>
    #     <% end %>
    #   </div>
    #   <%= astryx_component_side_nav(id: "app-nav", collapsible: true, button: false) do |nav| %>
    #     <%= nav.item(label: "Home", icon: :house, href: root_path, selected: true) %>
    #   <% end %>
    # @example A resizable column, its width saved for the next visit
    #   <%= astryx_component_side_nav(id: "workspace-nav", collapsible: true,
    #                                 resizable: { default_width: 260, min_width: 220, max_width: 360,
    #                                              auto_save_id: "workspace-nav" }) do |nav| %>
    #     <%= nav.item(label: "Home", icon: :house, href: root_path, selected: true) %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_side_nav

      SIZES = %i[sm md lg].freeze
      # Poetry's square icon buttons for the original's sm, md and lg: 28, 32 and 36px.
      BUTTON_SIZES = { sm: :"icon-sm", md: :icon, lg: :"icon-lg" }.freeze
      # The tooltip's own opening actions the controller answers instead: a
      # rail row's name shows only while the column is a rail.
      GATED = /\A(pointermove|focus)->poetry--core--tooltip#/
      # The original's resizable: true, in pixels.
      RESIZABLE_DEFAULTS = { default_width: 260, min_width: 180, max_width: 480 }.freeze
      RESIZABLE_KEYS = %i[default_width min_width max_width auto_save_id].freeze

      AGENT_RULES = [
        "Build the navigation in the block with nav.section(title:) { nav.item(label:, ...) }; nav.item with a block nests rows.",
        "Mark the current page with selected: true on its row; it carries aria-current=\"page\".",
        "The header slot takes nav.heading(heading:, href:); a block on nav.heading gives it a menu of with_item rows; " \
        "superheading_href: and subheading_href: make those lines links of their own.",
        "A collapse button outside the nav is poetry_button(**Community::AstryxComponentSideNav::Component" \
        ".collapse_button_options(controls: <the nav's id:>)); give that nav collapsible: true and button: false.",
        "Give every row an icon: in a collapsible nav; the rail shows only rows with an icon.",
        "end_content: is passive (a badge, a count); controls go in actions:.",
        "resizable: true or { default_width:, min_width:, max_width: } adds the resize handle; never compose " \
        "astryx_component_resize_handle beside the nav yourself. Give the nav an id: to keep the width across visits."
      ].freeze

      requires_content "the navigation: nav.section and nav.item rows"

      renders_one :header, doc: "Held at the top: the product's name, usually nav.heading(heading:, href:)."
      renders_one :top_content, doc: "Held below the header: a create button, a search field."
      renders_one :footer, doc: "Held at the bottom above the icons: a section of rows, a promotion."
      renders_one :footer_icons, doc: "The row of icon buttons at the bottom, after the collapse button."

      option :label, :string, doc: "The navigation landmark's name; \"Side navigation\" when blank."
      option :collapsible, :boolean, default: false,
                                     doc: "Adds the collapse button, which narrows the column to a rail of icons."
      option :collapsed, :boolean, default: false, doc: "With collapsible: true, starts as the rail."
      option :button, :boolean, default: true,
                                doc: "With collapsible: true, puts the collapse button first in the footer icons; " \
                                     "false leaves it for nav.collapse_button wherever the page puts it."
      option :collapse_label, :string, doc: "The collapse button's name while expanded; \"Collapse sidebar\" when blank."
      option :expand_label, :string, doc: "The collapse button's name while a rail; \"Expand sidebar\" when blank."
      option :resizable, ActiveModel::Type::Value.new, default: false,
                                                       doc: "true (260px, 180 to 480) or { default_width:, min_width:, max_width:, " \
                                                            "auto_save_id: }: a resize handle over the end edge. auto_save_id: names " \
                                                            "the key the width is saved under; without it nothing is saved."

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-side-nav") do
            register
            value :collapsed, from: :rail_now
            action :command, on: :command
            action :resize_key, on: :keydown, if: :resizable?
            action :resize_double_click, on: :dblclick, if: :resizable?
            action :resize_pointer_move, on: :pointermove, if: :resizable?
            action :resize_pointer_up, on: :pointerup, if: :resizable?
            action :resize_pointer_cancel, on: :pointercancel, if: :resizable?
          end
        end
        on :collapse_button do
          controller(:"community--astryx-component-side-nav") { action :toggle, on: :click }
        end
        on :group_toggle do
          controller(:"community--astryx-component-side-nav") { action :toggle_group, on: :click }
        end
        on :rail do
          controller(:"community--astryx-component-side-nav") do
            action :rail_pointer_move, on: :pointermove
            action :rail_focus, on: :focus
          end
        end
      end

      part "astryx-component-side-nav", "The <nav> landmark, 260px wide (48px as a rail) and as tall as its container",
           states: { "data-collapsible" => "set with collapsible: true",
                     "data-collapsed" => "set while the column is the rail",
                     "data-resizable" => "set with resizable:; the resize handle is its last child" }
      part "astryx-component-side-nav-sticky-top", "The header and the top content, held at the top"
      part "astryx-component-side-nav-header", "The header slot, display: contents"
      part "astryx-component-side-nav-top", "The top content"
      part "astryx-component-side-nav-content", "The navigation, which scrolls"
      part "astryx-component-side-nav-sticky-bottom", "The footer and the footer icons, held at the bottom"
      part "astryx-component-side-nav-footer", "The footer slot, display: contents"
      part "astryx-component-side-nav-footer-icons", "The row of the collapse button and the footer icons"
      part "astryx-component-side-nav-section", "A section: role=group named by its title"
      part "astryx-component-side-nav-item", "A row and its nested group",
           states: { "data-depth" => "how deep it is nested, 0 at the top", "data-has-icon" => "set when it has an icon" }
      part "astryx-component-side-nav-row", "A row's link or button (tooltip-trigger in a rail with its tooltip), " \
                                            "or the div holding a row's link beside its toggle and actions",
           states: { "data-selected" => "set on the current page's row", "data-size" => "sm, md or lg" }
      part "astryx-component-side-nav-group", "A row's nested rows, role=group",
           states: { "data-state" => "open or closed" }
      part "astryx-component-side-nav-heading", "The heading: a div, a link, or the menu's button",
           states: { "data-links" => "set when a line links on its own, or a menu sits beside a link: the div holds the links",
                     "data-menu" => "set when the heading has a menu" }

      # Reads the block first: it builds the rows and fills the slots.
      # @api private
      def before_render
        ensure_content!
      end

      # The landmark: the held top, the scrolling navigation, the held bottom.
      # @api private
      def call
        rows = content
        top = sticky_top
        bottom = sticky_bottom
        flags = {}
        flags["data-after-top"] = "" if top
        flags["data-before-bottom"] = "" if bottom
        scroller = element_tag(:div, rows, **element_attributes(:content, flags))
        element_tag(:nav, safe_join([ top, scroller, bottom, resize_handle ].compact), **root_attributes)
      end

      # The landmark's attributes: its id (the collapse button controls it),
      # its name and its state.
      def root_attributes
        attrs = { "id" => nav_id, "aria-label" => label.presence || phrase(:label, "Side navigation") }
        attrs["data-collapsible"] = "" if collapsible
        attrs["data-collapsed"] = "" if rail_now
        attrs["data-resizable"] = "" if resizable?
        super(attrs)
      end

      # Whether the column renders as the rail.
      # @return [Boolean]
      def rail_now = collapsible && collapsed

      # Whether the column carries a resize handle.
      # @return [Boolean]
      def resizable? = !resize_config.nil?

      # A section: a small muted title above its rows, role=group named by it.
      # @param title [String] the title, which names the group
      # @param subtitle [String, nil] a second muted line under the title
      # @param header_hidden [Boolean] hides the title (and inerts end_content) but keeps it as the group's name
      # @param end_content [String, nil] content at the end of the title's line
      # @param attrs [Hash] the section's own attributes
      # @return [ActiveSupport::SafeBuffer]
      def section(title:, subtitle: nil, header_hidden: false, end_content: nil, **attrs, &block)
        raise ArgumentError, "astryx_component_side_nav section needs a block of rows" unless block

        title_id = next_id("section")
        titles = [ element_tag(:span, title, **element_attributes(:section_title, { "id" => title_id })) ]
        titles << element_tag(:span, subtitle, **element_attributes(:section_subtitle)) if subtitle.present?
        header = [ element_tag(:span, safe_join(titles), **element_attributes(:section_titles)) ]
        if end_content.present?
          header << element_tag(:span, end_content, **element_attributes(:section_end, { "inert" => header_hidden }))
        end
        header_attrs = header_hidden ? { "data-hidden" => "" } : {}
        rows = element_tag(:div, capture(self, &block), **element_attributes(:section_items))
        section_attrs = element_attributes(:section, { "role" => "group", "aria-labelledby" => title_id })
        element_tag(:div, safe_join([ element_tag(:div, safe_join(header), **element_attributes(:section_header, header_attrs)), rows ]),
                    **Poetry::Core::HTML::Attributes.merged(section_attrs, attrs))
      end

      # One row. With href: a link, without one a button; selected: marks
      # the current page. A block nests rows under it: the row itself is
      # their disclosure, or with href: a chevron button beside the link is.
      # @param label [String] the row's text and name
      # @param icon [Symbol, String, nil] a Lucide name, or markup
      # @param selected_icon [Symbol, String, nil] the icon while selected
      # @param href [String, nil] the destination
      # @param selected [Boolean] the current page
      # @param disabled [Boolean] keeps the row's tab stop, but it does nothing
      # @param end_content [String, nil] passive content after the label (a badge, a count)
      # @param actions [String, nil] controls at the row's end, beside its link
      # @param open [Boolean] whether the nested rows show at first
      # @param collapsible [Boolean] false shows the nested rows always, with no disclosure
      # @param size [Symbol] :sm, :md or :lg: 28, 32 or 36px
      # @param attrs [Hash] the link's or button's own attributes
      # @return [ActiveSupport::SafeBuffer]
      def item(label:, icon: nil, selected_icon: nil, href: nil, selected: false, disabled: false, end_content: nil, # rubocop:disable Metrics/ParameterLists -- the original's props
               actions: nil, open: true, collapsible: true, size: :md, **attrs, &block)
        size = size.to_sym
        raise ArgumentError, "astryx_component_side_nav item size: must be one of #{SIZES.inspect}" unless SIZES.include?(size)

        row = Row.new(label:, icon: selected && selected_icon ? selected_icon : icon, href:, selected:, disabled:,
                      end_content:, actions:, size:, depth:, attrs:)
        children = block && nested { capture(self, &block) }.presence
        row.group_id = next_id("group") if children
        row.toggles = children && collapsible && !@in_flyout
        row.open = !row.toggles || open
        rail = self.collapsible && !@in_flyout && depth.zero? && icon.present?

        parts = [ rail && !children ? rail_tooltip(row) { |wiring| pill(row, wiring) } : pill(row) ]
        parts << rail_flyout(row, &block) if rail && children
        parts << group(row, children) if children
        state = { "data-depth" => row.depth.to_s }
        state["data-has-icon"] = "" if icon.present?
        state["data-flyout"] = "" if rail && children
        state["data-in-flyout"] = "" if @in_flyout
        element_tag(:div, safe_join(parts), **element_attributes(:item, state))
      end

      # The heading: the product's name, a link with href:, and with a block
      # a menu of the rows the block adds (with_item, with_separator, as
      # poetry_dropdown_menu takes them). With superheading_href: or
      # subheading_href: each line with an address is its own link and the
      # icon links to href:; with a menu as well, the rest of the heading
      # opens the menu and the links sit above it.
      # @param heading [String] the name
      # @param href [String, nil] where the name links
      # @param superheading_href [String, nil] where the superheading links, on its own
      # @param subheading_href [String, nil] where the subheading links, on its own
      # @param icon [Symbol, String, nil] a Lucide name drawn at 20px, or markup
      # @param nav_icon [Symbol, nil] a Lucide name in the original's 32px primary circle
      # @param superheading [String, nil] a muted line above the name
      # @param subheading [String, nil] a muted line below the name
      # @param end_content [String, nil] content at the heading's end, outside its links and its menu's button
      # @param menu_size [Symbol] with a block, the menu's size (the original's
      #   NavHeadingMenu size): :sm, :md or :lg sets the panel's minimum
      #   width (160, 200 or 240px) and each row's padding
      # @return [ActiveSupport::SafeBuffer]
      def heading(heading:, href: nil, superheading_href: nil, subheading_href: nil, icon: nil, nav_icon: nil, # rubocop:disable Metrics/ParameterLists -- the original's props
                  superheading: nil, subheading: nil, end_content: nil, menu_size: :md, &menu)
        size = menu_size.to_s.to_sym
        raise ArgumentError, "astryx_component_side_nav heading menu_size: must be one of #{SIZES.inspect}" unless SIZES.include?(size)

        mark = heading_mark(icon, nav_icon)
        state = {}
        state["data-has-icon"] = "" if mark
        state["data-nav-icon"] = "" if nav_icon
        state["data-menu"] = "" if menu
        inner = ->(chevron) { safe_join([ mark, heading_text(heading, superheading, subheading, chevron) ].compact) }
        end_tag = end_content.present? ? element_tag(:span, end_content, **element_attributes(:heading_end)) : nil
        links = HeadingLinks.new(heading:, superheading:, subheading:, href: href.presence,
                                 superheading_href: superheading_href.presence, subheading_href: subheading_href.presence)

        if links.lines? || (menu && links.any?)
          state["data-links"] = ""
          return menu ? linked_heading_menu(links, mark, end_tag, state, size:, &menu) : linked_heading(links, mark, end_tag, state)
        end
        return heading_menu(heading, inner.call(true), end_tag, state, size:, &menu) if menu
        return element_tag(:div, safe_join([ inner.call(false), end_tag ].compact), **element_attributes(:heading, state)) if href.blank?

        if end_tag
          link = element_tag(:a, inner.call(false), **element_attributes(:heading_link, { "href" => href }))
          return element_tag(:div, safe_join([ link, end_tag ]), **element_attributes(:heading, state))
        end

        link_attrs = element_attributes(:heading, state.merge("href" => href))
        return element_tag(:a, inner.call(false), **link_attrs) unless collapsible && mark

        tooltip(heading) { |wiring| element_tag(:a, inner.call(false), **Poetry::Core::HTML::Attributes.merged(link_attrs, wiring)) }
      end

      # The collapse button: a ghost icon button whose chevron turns as the
      # column narrows. Rendered for you in the footer icons; with
      # button: false, put it where the page wants it inside the nav. A
      # block replaces the chevron; the button stays icon-only and named.
      # @param label [String, nil] its name in both states; "Collapse
      #   sidebar" and "Expand sidebar" (or collapse_label: and
      #   expand_label:) when blank
      # @param size [Symbol] :sm, :md or :lg: a 28, 32 or 36px square
      # @return [ActiveSupport::SafeBuffer]
      def collapse_button(label: nil, size: :sm, &icon)
        names = self.class.collapse_names(label.presence, collapse_label.presence, expand_label.presence)
        attrs = Poetry::Core::HTML::Attributes.merged(
          stimulus_attributes_for(:collapse_button),
          { "aria-expanded" => (!rail_now).to_s, "aria-controls" => nav_id, "class" => css(:collapse_button),
            "data-astryx-component-side-nav-collapse-button" => "",
            "data-collapse-label" => names[:collapse], "data-expand-label" => names[:expand] }
        )
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: self.class.button_size(size),
                                                   label: rail_now ? names[:expand] : names[:collapse], **attrs.symbolize_keys)
        glyph = icon ? capture(&icon) : icon_tag(:"chevron-left", :collapse_chevron)
        render(button) { glyph }
      end

      # The options of a collapse button placed anywhere on the page, outside
      # the nav it drives, for poetry_button: a ghost icon button whose
      # command (--toggle, commandfor the nav's id) narrows or widens that
      # nav. The nav's controller keeps its aria-expanded, its name and a
      # chevron with the class astryx-component-side-nav-collapse-chevron in
      # step.
      # @param controls [String] the side nav's id: (the id: given to astryx_component_side_nav)
      # @param label [String, nil] its name in both states; "Collapse sidebar" and "Expand sidebar" when blank
      # @param size [Symbol] :sm, :md (the default) or :lg: a 28, 32 or 36px square
      # @param collapsed [Boolean] the nav's collapsed:, so the first render agrees with it
      # @return [Hash] options for poetry_button
      def self.collapse_button_options(controls:, label: nil, size: :md, collapsed: false)
        raise ArgumentError, "astryx_component_side_nav collapse_button_options needs controls: (the nav's id)" if controls.blank?

        names = collapse_names(label.presence)
        { variant: :ghost, size: button_size(size), label: collapsed ? names[:expand] : names[:collapse],
          command: "--toggle", commandfor: controls, "aria-expanded": (!collapsed).to_s, "aria-controls": controls,
          "data-astryx-component-side-nav-collapse-button": "",
          "data-collapse-label": names[:collapse], "data-expand-label": names[:expand] }
      end

      # The collapse button's names while expanded and while a rail.
      # @api private
      def self.collapse_names(label, collapse = nil, expand = nil)
        { collapse: label || collapse || I18n.t("community.astryx_component_side_nav.collapse", default: "Collapse sidebar"),
          expand: label || expand || I18n.t("community.astryx_component_side_nav.expand", default: "Expand sidebar") }
      end

      # Poetry's square icon button for the original's sm, md and lg.
      # @api private
      def self.button_size(size)
        BUTTON_SIZES.fetch(size.to_s.to_sym) do
          raise ArgumentError, "astryx_component_side_nav collapse button size: must be one of #{BUTTON_SIZES.keys.inspect}"
        end
      end

      private

      # What one row is: its options, and what its children make of it.
      Row = Struct.new(:label, :icon, :href, :selected, :disabled, :end_content, :actions, :size, :depth, :attrs,
                       :group_id, :toggles, :open, keyword_init: true) do
        # The row itself is the disclosure: nested rows and no link.
        def row_toggle? = toggles && href.blank?

        # A chevron button beside the link is the disclosure.
        def split? = toggles && href.present?

        # A div holds the link beside its toggle or actions.
        def wrapped? = split? || actions.present?

        # The row's own action is off; a disabled disclosure still opens.
        def action_disabled? = disabled && !row_toggle?
      end

      # A heading's lines and where each links.
      HeadingLinks = Struct.new(:heading, :superheading, :subheading, :href, :superheading_href, :subheading_href,
                                keyword_init: true) do
        # A supporting line links on its own.
        def lines? = !!(superheading_href || subheading_href)

        # Any line or the name links.
        def any? = lines? || !href.nil?
      end

      def nav_id = @nav_id ||= poetry_instance_id("astryx-component-side-nav")

      # resizable: as widths in pixels and a save key, or nil when the
      # column is not resizable.
      def resize_config
        return @resize_config if defined?(@resize_config)

        @resize_config = case resizable
        when nil, false then nil
        when true then RESIZABLE_DEFAULTS.merge(auto_save_id: nil)
        when Hash then resize_options(resizable)
        else raise ArgumentError, "astryx_component_side_nav resizable: must be true, false or a Hash of #{RESIZABLE_KEYS.inspect}"
        end
      end

      def resize_options(given)
        options = given.to_h.transform_keys(&:to_sym)
        unknown = options.keys - RESIZABLE_KEYS
        raise ArgumentError, "astryx_component_side_nav resizable: does not take #{unknown.inspect}" if unknown.any?

        widths = RESIZABLE_DEFAULTS.to_h do |key, fallback|
          width = options.fetch(key, nil) || fallback
          raise ArgumentError, "astryx_component_side_nav resizable: #{key} must be a number of pixels" unless width.is_a?(Numeric) && width.positive?

          [ key, width ]
        end
        widths.merge(auto_save_id: options.fetch(:auto_save_id, nil))
      end

      # The localStorage key the width is saved under: auto_save_id:, as the
      # original's autoSaveId; without it nothing is saved.
      def save_key
        key = resize_config[:auto_save_id]
        return if key.blank? || key == false

        key.to_s
      end

      # The original's overlay handle: Astryx's ResizeHandle laid over the
      # column's end edge inside it, its grip shown on hover, focus and
      # drag, sizing the column by its id.
      def resize_handle
        return unless resizable?

        config = resize_config
        handle = Community::AstryxComponentResizeHandle::Component.new(
          controls: nav_id, id: "#{nav_id}-handle", default_size: config[:default_width], min_size: config[:min_width],
          max_size: config[:max_width], always_visible: false, pill_placement: :end, auto_save_id: save_key,
          label: phrase(:resize_sidebar, "Resize sidebar"), class: css(:resize_handle)
        )
        render(handle)
      end

      # The header and the top content, held at the top.
      def sticky_top
        return unless header? || top_content?

        parts = []
        parts << element_tag(:div, header.to_s, **element_attributes(:header)) if header?
        parts << element_tag(:div, top_content.to_s, **element_attributes(:top)) if top_content?
        element_tag(:div, safe_join(parts), **element_attributes(:sticky_top))
      end

      # The footer and the row of the collapse button and the footer icons,
      # held at the bottom.
      def sticky_bottom
        show_button = collapsible && button
        return unless footer? || footer_icons? || show_button

        parts = []
        parts << element_tag(:div, footer.to_s, **element_attributes(:footer)) if footer?
        if show_button || footer_icons?
          icons = [ (collapse_button if show_button), (footer_icons.to_s if footer_icons?) ].compact
          parts << element_tag(:div, safe_join(icons), **element_attributes(:footer_icons))
        end
        element_tag(:div, safe_join(parts), **element_attributes(:sticky_bottom))
      end

      # An id under the nav's, numbered in render order.
      def next_id(kind) = "#{nav_id}-#{kind}-#{@id_count = (@id_count || 0) + 1}"

      def depth = @depth || 0

      # Builds the nested rows one level deeper.
      def nested
        @depth = depth + 1
        yield
      ensure
        @depth -= 1
      end

      # The row's pill: the link or button itself, or the div that holds it
      # beside its chevron toggle and its actions.
      def pill(row, wiring = nil)
        return primary(row, :row, wiring) unless row.wrapped?

        parts = [ primary(row, :primary, wiring) ]
        parts << group_toggle(row) if row.split?
        parts << element_tag(:span, row.actions, **element_attributes(:actions)) if row.actions.present?
        state = pill_state(row)
        state["data-wrapper"] = ""
        state["data-actions"] = "" if row.actions.present?
        element_tag(:div, safe_join(parts), **element_attributes(:row, state))
      end

      # The row's link or button: its icon, label, end content and, when the
      # row is the disclosure, its chevron.
      def primary(row, part, wiring)
        link = row.href.present? && !row.action_disabled?
        attrs = part == :row ? pill_state(row) : { "data-depth" => row.depth.to_s }
        attrs[link ? "href" : "type"] = link ? row.href : "button"
        attrs["aria-current"] = "page" if row.selected
        attrs["aria-disabled"] = "true" if row.action_disabled?
        if row.row_toggle?
          attrs["aria-expanded"] = row.open.to_s
          attrs["aria-controls"] = row.group_id
        end
        own = element_attributes(part, attrs, stimulus: row.row_toggle? ? :group_toggle : false)
        merged = Poetry::Core::HTML::Attributes.merged(own, row.attrs, wiring)
        element_tag(link ? :a : :button, row_inner(row), **merged.symbolize_keys)
      end

      # What the pill carries for the stylesheet.
      def pill_state(row)
        state = { "data-size" => row.size.to_s, "data-depth" => row.depth.to_s }
        state["data-selected"] = "" if row.selected
        state["data-disabled"] = "" if row.action_disabled?
        state
      end

      def row_inner(row)
        parts = [ row_icon(row.icon), element_tag(:span, row.label, **element_attributes(:label)) ]
        parts << element_tag(:span, row.end_content, **element_attributes(:end)) if row.end_content.present?
        parts << icon_tag(:"chevron-down", :chevron) if row.row_toggle?
        safe_join(parts.compact)
      end

      # The chevron button beside a link that has nested rows.
      def group_toggle(row)
        expand = phrase(:expand_item, "Expand %{label}", label: row.label)
        collapse = phrase(:collapse_item, "Collapse %{label}", label: row.label)
        attrs = { "type" => "button", "aria-expanded" => row.open.to_s, "aria-controls" => row.group_id,
                  "aria-label" => row.open ? collapse : expand, "data-expand-label" => expand, "data-collapse-label" => collapse }
        element_tag(:button, icon_tag(:"chevron-down", :chevron), **element_attributes(:toggle, attrs, stimulus: :group_toggle))
      end

      # The nested rows: a grid that closes to nothing, inert while closed.
      def group(row, children)
        label_id = "#{row.group_id}-label"
        attrs = { "id" => row.group_id, "role" => "group", "aria-labelledby" => label_id,
                  "data-state" => row.open ? "open" : "closed" }
        unless row.open
          attrs["aria-hidden"] = "true"
          attrs["inert"] = true
        end
        inner = safe_join([ element_tag(:span, row.label, id: label_id, hidden: true), children ])
        element_tag(:div, element_tag(:div, inner, **element_attributes(:group_inner)), **element_attributes(:group, attrs))
      end

      # A rail row's name in Poetry's tooltip, at its end; the controller
      # opens it only while the column is the rail.
      def rail_tooltip(row, &)
        tooltip(row.label, &)
      end

      def tooltip(words)
        tip = Poetry::Ui::Tooltip::Component.new(side: :right, side_offset: 4, delay_duration: 200, class: "contents",
                                                 content_class: "astryx-component-tooltip")
        render(tip) do |bubble|
          bubble.with_trigger(compose: true) { |wiring| yield(gated(wiring)) }
          words
        end
      end

      # The tooltip's wiring, flat, with its pointer and focus openers
      # handed to the controller.
      def gated(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1}" }
        data["data-action"] = data["data-action"].to_s.split.grep_v(GATED).join(" ")
        flat = { "id" => wiring[:id] }.merge(data)
        flat["aria-describedby"] = wiring[:"aria-describedby"] if wiring[:"aria-describedby"]
        Poetry::Core::HTML::Attributes.merged(flat, stimulus_attributes_for(:rail))
      end

      # A rail row with nested rows: an icon button that opens them in a
      # flyout beside the rail, under the row's name.
      def rail_flyout(row, &block)
        rows = flyout { capture(self, &block) }
        name = phrase(:submenu, "%{label} submenu", label: row.label)
        panel = Poetry::Ui::Popover::Component.new(
          side: :right, align: :start, side_offset: 4, label: name, class: "contents",
          content_class: "astryx-component-popover astryx-component-popover-padding-1 #{css(:flyout)}"
        )
        render(panel) do |popover|
          popover.with_trigger(compose: true) do |wiring|
            state = pill_state(row).merge("type" => "button", "class" => "#{css(:row)} #{css(:flyout_trigger)}")
            attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:flyout_trigger, state), flat(wiring))
            element_tag(:button, safe_join([ row_icon(row.icon), element_tag(:span, row.label, **element_attributes(:label)) ]),
                        **attrs.symbolize_keys)
          end
          safe_join([ element_tag(:div, row.label, **element_attributes(:flyout_header)), rows ])
        end
      end

      # Builds a flyout's rows at the top level: their own nested rows stay
      # shown, and none takes a rail tooltip.
      def flyout
        saved = [ @depth, @in_flyout ]
        @depth = 0
        @in_flyout = true
        yield
      ensure
        @depth, @in_flyout = saved
      end

      def flat(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1}" }
        wiring.except(:data).transform_keys(&:to_s).merge(data)
      end

      def row_icon(icon)
        return if icon.blank?
        return element_tag(:span, icon, **element_attributes(:icon_box)) if icon.is_a?(ActiveSupport::SafeBuffer)

        icon_tag(icon.to_sym, :icon)
      end

      def icon_tag(name, part)
        render(Poetry::Ui::Icon::Component.new(name:, class: css(part)))
      end

      # The heading's mark: a 20px icon, the original's primary circle, or markup.
      def heading_mark(icon, nav_icon)
        if nav_icon
          element_tag(:span, icon_tag(nav_icon.to_sym, :nav_icon_glyph), **element_attributes(:nav_icon))
        elsif icon.is_a?(ActiveSupport::SafeBuffer)
          element_tag(:span, icon, **element_attributes(:heading_icon))
        elsif icon.present?
          element_tag(:span, icon_tag(icon.to_sym, :heading_glyph), **element_attributes(:heading_icon))
        end
      end

      def heading_text(heading, superheading, subheading, chevron)
        main = [ element_tag(:span, heading, **element_attributes(:heading_main)) ]
        main << element_tag(:span, icon_tag(:"chevron-down", :heading_chevron_glyph), **element_attributes(:heading_chevron)) if chevron
        lines = []
        lines << element_tag(:span, superheading, **element_attributes(:heading_super)) if superheading.present?
        lines << element_tag(:span, safe_join(main), **element_attributes(:heading_row))
        lines << element_tag(:span, subheading, **element_attributes(:heading_sub)) if subheading.present?
        element_tag(:span, safe_join(lines), **element_attributes(:heading_text))
      end

      # The heading as the button of Poetry's dropdown menu, its rows the
      # block's, in the dropdown restyle's panel, sized by menu_size:. The
      # arrows wrap at the ends, as the original NavHeadingMenu's.
      def heading_menu(heading, inner, end_tag, state, size:, &menu)
        panel = "astryx-component-dropdown-menu #{css(:menu)} #{css(:"menu_#{size}")}"
        dropdown = Poetry::Ui::DropdownMenu::Component.new(align: :start, loop: true, class: "contents", content_class: panel)
        trigger = render(dropdown) do |built|
          built.with_trigger(compose: true) do |wiring|
            attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:heading, state.merge("type" => "button")), flat(wiring))
            element_tag(:button, inner, **attrs.symbolize_keys)
          end
          capture(built, &menu)
          nil
        end
        return trigger unless end_tag

        element_tag(:div, safe_join([ trigger, end_tag ]), **element_attributes(:heading_group, state))
      end

      # The heading whose lines link on their own, with no menu: the icon is
      # a link to href: named by the heading, a superheading or subheading
      # with an address a 10px muted link, the name with href: a 14px
      # semibold link in the foreground (the original's Link sizes), and
      # every line without one stays text.
      def linked_heading(links, mark, end_tag, state)
        lines = linked_lines(links, title_link(links))
        element_tag(:div, safe_join([ heading_icon_link(links, mark), lines, end_tag ].compact),
                    **element_attributes(:heading, state))
      end

      # The heading with a menu and links, as the original's mixed heading:
      # the lines with an address stay links, and a chevron after the name
      # is the button of Poetry's dropdown menu, named "<heading>, Open
      # menu", whose hit area covers the rest of the heading. The links and
      # the end content sit above that area. The panel is placed against the
      # whole heading, under it at its start.
      def linked_heading_menu(links, mark, end_tag, state, size:, &menu)
        panel = "astryx-component-dropdown-menu #{css(:menu)} #{css(:"menu_#{size}")}"
        dropdown = Poetry::Ui::DropdownMenu::Component.new(align: :start, loop: true, class: "contents", content_class: panel)
        render(dropdown) do |built|
          built.with_trigger(compose: true) do |wiring|
            trigger = flat(wiring)
            anchor = trigger.extract!("data-poetry--core--popper-target")
            title = links.href ? element_tag(:a, links.heading, **element_attributes(:heading_title, { "href" => links.href })) : nil
            row = element_tag(:span, safe_join([ title || element_tag(:span, links.heading, **element_attributes(:heading_main)),
                                                 heading_trigger(trigger, links.heading) ]),
                              **element_attributes(:heading_row))
            element_tag(:div, safe_join([ heading_icon_link(links, mark), linked_lines(links, row), end_tag ].compact),
                        **element_attributes(:heading, state.merge(anchor)))
          end
          capture(built, &menu)
          nil
        end
      end

      # The superheading, the name's line and the subheading of a heading
      # whose lines link on their own.
      def linked_lines(links, title)
        lines = []
        lines << heading_line(links.superheading, links.superheading_href, :heading_super) if links.superheading.present?
        lines << title
        lines << heading_line(links.subheading, links.subheading_href, :heading_sub) if links.subheading.present?
        element_tag(:span, safe_join(lines), **element_attributes(:heading_text))
      end

      # A supporting line: muted text, or a 10px muted link of its own.
      def heading_line(text, href, part)
        return element_tag(:span, text, **element_attributes(part)) unless href

        render(Community::AstryxComponentLink::Component.new(href:, color: :secondary, size: :xsm)) { text }
      end

      # The name beside linked lines: text, or a 14px semibold link in the
      # foreground.
      def title_link(links)
        return element_tag(:span, links.heading, **element_attributes(:heading_main)) unless links.href

        render(Community::AstryxComponentLink::Component.new(href: links.href, color: :primary, weight: :semibold)) { links.heading }
      end

      # The icon beside linked lines: a link to href: named by the heading
      # (in a collapsible nav, its name in the rail's tooltip), or the icon
      # alone.
      def heading_icon_link(links, mark)
        return mark unless mark && links.href

        attrs = element_attributes(:heading_icon_link, { "href" => links.href, "aria-label" => links.heading })
        return element_tag(:a, mark, **attrs) unless collapsible

        tooltip(links.heading) { |wiring| element_tag(:a, mark, **Poetry::Core::HTML::Attributes.merged(attrs, wiring)) }
      end

      # The menu's button beside linked lines: a 28px chevron named
      # "<heading>, Open menu", carrying the dropdown's trigger wiring.
      def heading_trigger(trigger, heading)
        own = element_attributes(:heading_trigger, { "type" => "button", "aria-label" => phrase(:open_menu, "%{heading}, Open menu", heading:) })
        attrs = Poetry::Core::HTML::Attributes.merged(own, trigger)
        element_tag(:button, icon_tag(:"chevron-down", :heading_chevron_glyph), **attrs.symbolize_keys)
      end

      def phrase(key, fallback, **values) = t("community.astryx_component_side_nav.#{key}", default: fallback, **values)
    end
  end
end
