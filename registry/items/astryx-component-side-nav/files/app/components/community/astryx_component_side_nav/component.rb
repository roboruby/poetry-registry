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
    # (heading:, href:, icon:) is the product's name for the header, and
    # with a block it opens a menu of its rows. The header, top content,
    # footer and footer icons are slots.
    #
    # collapsible: true adds a collapse button to the footer icons: it
    # narrows the column to a 48px rail of icons, where each row's name
    # shows in a tooltip, a row with nested rows opens them in a flyout
    # beside the rail, and rows without an icon step aside.
    #
    # Adapted from Astryx's SideNav (MIT, Copyright (c) 2026 Meta Platforms,
    # Inc.), https://github.com/meta/astryx, packages/core/src/SideNav/
    # (SideNav.tsx, SideNavSection.tsx, SideNavItem.tsx, SideNavHeading.tsx,
    # SideNavCollapseButton.tsx) and NavItem/navItemStyles.stylex.ts at
    # v0.7.22. Its resize handle, its rail's clip motion and its mobile
    # drawer and top bar modes are not ported.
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
    class Component < Poetry::Core::Component
      helper :astryx_component_side_nav

      SIZES = %i[sm md lg].freeze
      # The tooltip's own opening actions the controller answers instead: a
      # rail row's name shows only while the column is a rail.
      GATED = /\A(pointermove|focus)->poetry--core--tooltip#/

      AGENT_RULES = [
        "Build the navigation in the block with nav.section(title:) { nav.item(label:, ...) }; nav.item with a block nests rows.",
        "Mark the current page with selected: true on its row; it carries aria-current=\"page\".",
        "The header slot takes nav.heading(heading:, href:); a block on nav.heading gives it a menu of with_item rows.",
        "Give every row an icon: in a collapsible nav; the rail shows only rows with an icon.",
        "end_content: is passive (a badge, a count); controls go in actions:."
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

      use_stimulus do
        on :root do
          controller(:"community--astryx-component-side-nav") do
            register
            value :collapsed, from: :rail_now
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
                     "data-collapsed" => "set while the column is the rail" }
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
      part "astryx-component-side-nav-heading", "The heading: a div, a link, or the menu's button"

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
        element_tag(:nav, safe_join([ top, scroller, bottom ].compact), **root_attributes)
      end

      # The landmark's attributes: its id (the collapse button controls it),
      # its name and its state.
      def root_attributes
        attrs = { "id" => nav_id, "aria-label" => label.presence || phrase(:label, "Side navigation") }
        attrs["data-collapsible"] = "" if collapsible
        attrs["data-collapsed"] = "" if rail_now
        super(attrs)
      end

      # Whether the column renders as the rail.
      # @return [Boolean]
      def rail_now = collapsible && collapsed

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
      # the button that opens a menu of the rows the block adds (with_item,
      # with_separator, as poetry_dropdown_menu takes them).
      # @param heading [String] the name
      # @param href [String, nil] where the name links (no menu)
      # @param icon [Symbol, String, nil] a Lucide name drawn at 20px, or markup
      # @param nav_icon [Symbol, nil] a Lucide name in the original's 32px primary circle
      # @param superheading [String, nil] a muted line above the name
      # @param subheading [String, nil] a muted line below the name
      # @param end_content [String, nil] content at the heading's end, outside its link
      # @param menu_size [Symbol] with a block, the menu's size (the original's
      #   NavHeadingMenu size): :sm, :md or :lg sets the panel's minimum
      #   width (160, 200 or 240px) and each row's padding
      # @return [ActiveSupport::SafeBuffer]
      def heading(heading:, href: nil, icon: nil, nav_icon: nil, superheading: nil, subheading: nil, end_content: nil, menu_size: :md, &menu) # rubocop:disable Metrics/ParameterLists -- the original's props
        size = menu_size.to_s.to_sym
        raise ArgumentError, "astryx_component_side_nav heading menu_size: must be one of #{SIZES.inspect}" unless SIZES.include?(size)

        mark = heading_mark(icon, nav_icon)
        state = {}
        state["data-has-icon"] = "" if mark
        state["data-nav-icon"] = "" if nav_icon
        state["data-menu"] = "" if menu
        inner = ->(chevron) { safe_join([ mark, heading_text(heading, superheading, subheading, chevron) ].compact) }
        end_tag = end_content.present? ? element_tag(:span, end_content, **element_attributes(:heading_end)) : nil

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
      # collapse_button: false, put it where the page wants it inside the nav.
      # @return [ActiveSupport::SafeBuffer]
      def collapse_button
        collapse = collapse_label.presence || phrase(:collapse, "Collapse sidebar")
        expand = expand_label.presence || phrase(:expand, "Expand sidebar")
        attrs = Poetry::Core::HTML::Attributes.merged(
          stimulus_attributes_for(:collapse_button),
          { "aria-expanded" => (!rail_now).to_s, "aria-controls" => nav_id, "class" => css(:collapse_button),
            "data-astryx-component-side-nav-collapse-button" => "",
            "data-collapse-label" => collapse, "data-expand-label" => expand }
        )
        button = Poetry::Ui::Button::Component.new(variant: :ghost, size: :"icon-sm", label: rail_now ? expand : collapse,
                                                   **attrs.symbolize_keys)
        render(button) { icon_tag(:"chevron-left", :collapse_chevron) }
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

      def nav_id = @nav_id ||= poetry_instance_id("astryx-component-side-nav")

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

      def phrase(key, fallback, **values) = t("community.astryx_component_side_nav.#{key}", default: fallback, **values)
    end
  end
end
