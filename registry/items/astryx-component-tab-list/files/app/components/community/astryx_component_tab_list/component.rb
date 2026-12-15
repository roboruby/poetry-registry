# frozen_string_literal: true

module Community
  module AstryxComponentTabList
    # A strip of tabs: a <nav> landmark named "Tabs" (or label:) whose tabs
    # are links or buttons, the current one marked aria-current="true", or,
    # with role: :tablist, the tabs pattern (role="tablist", role="tab",
    # aria-selected and aria-controls). The selected tab reads in the
    # foreground, semibold, over a 2px indicator on its bottom edge; the
    # others are muted and take a faint tint under the pointer.
    #
    # Tabs are written in the block with list.tab(value:, label:, ...),
    # whose own block is the tab's end content (a badge, a status dot).
    # list.menu(label:, options: [...]) adds the original's TabMenu: a
    # tab-shaped trigger opening poetry_dropdown_menu in the dropdown
    # restyle, its options radio rows, the trigger showing the chosen
    # option's label and the indicator while one of them is the value.
    # Anything else the block prints (action buttons) sits in the strip.
    #
    # The server renders the selection from value:. A small controller does
    # what changes after load: a press on a button tab (or a menu row) moves
    # the selection and dispatches community--astryx-component-tab-list:change
    # with { value }; the arrow keys, Home and End move focus along the
    # strip, which is one Tab stop; a strip narrower than its tabs scrolls,
    # fades at the edges that hide tabs, offers arrow buttons to a pointer
    # that can hover, and keeps the selected tab in view.
    #
    # With controlled: true the page owns the selection, as the original's
    # value and onChange do: a press only dispatches the change, and the
    # selection moves when the page sets the value, with a button's command
    # "--value" (commandfor the list's id:) or by writing the root's
    # data-community--astryx-component-tab-list-value-value. Setting the
    # value dispatches nothing, in either mode, and the attribute follows
    # every selection the strip shows.
    #
    # Adapted from Astryx's TabList, Tab and TabMenu (MIT, Copyright (c)
    # 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TabList/ at v0.7.22 (TabList.tsx, Tab.tsx,
    # TabMenu.tsx, TabListContext.ts, tab.markers.stylex.ts and
    # tabFocusRing.stylex.ts).
    #
    # @example Tabs that switch a view, one with a count
    #   <%= astryx_component_tab_list(value: "inbox") do |list| %>
    #     <%= list.tab(value: "inbox", label: "Inbox") do %>
    #       <%= poetry_badge(variant: :destructive) { tag.span("5", class: "astryx-component-badge-label") } %>
    #     <% end %>
    #     <%= list.tab(value: "sent", label: "Sent") %>
    #   <% end %>
    # @example Page links with a menu of more pages
    #   <%= astryx_component_tab_list(value: "projects", divider: true) do |list| %>
    #     <%= list.tab(value: "home", label: "Home", href: root_path) %>
    #     <%= list.tab(value: "projects", label: "Projects", href: projects_path) %>
    #     <%= list.menu(label: "More", options: [{ value: "billing", label: "Billing" }, { value: "reports", label: "Reports" }]) %>
    #   <% end %>
    # @example The tabs pattern, each tab naming its panel
    #   <%= astryx_component_tab_list(value: "general", role: :tablist, label: "Settings") do |list| %>
    #     <%= list.tab(value: "general", label: "General", panel_id: "panel-general") %>
    #     <%= list.tab(value: "advanced", label: "Advanced", panel_id: "panel-advanced") %>
    #   <% end %>
    # @example Controlled: a press only asks, and the page moves the selection
    #   <%= astryx_component_tab_list(value: "overview", controlled: true, label: "Project", id: "project-tabs") do |list| %>
    #     <%= list.tab(value: "overview", label: "Overview") %>
    #     <%= list.tab(value: "files", label: "Files") %>
    #   <% end %>
    #   <%= poetry_button(variant: :secondary, command: "--value", commandfor: "project-tabs", value: "files") { "See all files" } %>
    class Component < Poetry::Core::Component
      helper :astryx_component_tab_list

      SIZES = %i[sm md lg].freeze
      LAYOUTS = %i[hug fill].freeze
      OVERFLOWS = %i[auto scroll visible].freeze

      AGENT_RULES = [
        "Write the tabs in the block with list.tab(value:, label:); its block is non-interactive end content (a badge, a status dot).",
        "value: selects the tab (or menu option) with that value; listen for community--astryx-component-tab-list:change for a press.",
        "controlled: true when the page decides what a press selects: the press only dispatches :change, and the page sets " \
        "the value with a \"--value\" command (commandfor the list's id:) or the value attribute, which dispatch nothing.",
        "Use role: :tablist only when the strip switches panels in place, with panel_id: on every tab; " \
        "only tabs may sit in a tablist, so no list.menu or other controls there.",
        "list.menu(label:, options: [{ value:, label:, icon: }]) gathers extra tabs in a menu; never put a link or button in a tab."
      ].freeze

      requires_content "the tabs: list.tab(value:, label:) for each"

      use_stimulus do
        on :root do
          controller :"community--astryx-component-tab-list" do
            register
            value :tabs, from: :tablist?
            value :scrolls, from: :scrolls?
            value :value, from: :chosen_value
            value :controlled, if: :controlled
            action :press, on: :click
            action :key, on: :keydown
            action :focused, on: :focusin
            action :chosen, on: :"poetry:menu:change"
            action :morphed, on: :"turbo:morph-element"
            action :command, on: :command
          end
        end
        on :strip do
          controller :"community--astryx-component-tab-list" do
            target :strip
            action :edges, on: :scroll
          end
        end
        on :scroll_start do
          controller :"community--astryx-component-tab-list" do
            target :start_arrow
            action :hold, on: :mousedown
            action :back, on: :click
          end
        end
        on :scroll_end do
          controller :"community--astryx-component-tab-list" do
            target :end_arrow
            action :hold, on: :mousedown
            action :ahead, on: :click
          end
        end
      end

      option :value, :string, doc: "The selected tab's value: a list.tab's value: or a list.menu option's."
      option :size, :symbol, default: :md, doc: "sm, md or lg: tabs at least 28, 32 or 36px tall."
      option :layout, :symbol, default: :hug,
                               doc: "hug sizes each tab to its content; fill stretches the tabs equally across the strip."
      option :divider, :boolean, default: false,
                                 doc: "A 1px border-colour rule under the strip, 4px below the tabs, the indicator on it."
      option :full_bleed, :boolean, default: false,
                                    doc: "Reaches out through the container's --astryx-container-padding-inline-* to its edges."
      option :role, :string, doc: "tablist for the tabs pattern; unset, a <nav> landmark; any other role is kept on the <nav>."
      option :overflow, :symbol, default: :auto,
                                 doc: "auto and scroll scroll a strip narrower than its tabs; visible lets them spill out."
      option :label, :string, doc: "The strip's accessible name; \"Tabs\" when blank."
      option :controlled, :boolean, default: false,
                                    doc: "A press only dispatches :change; the page moves the selection with a \"--value\" command " \
                                         "or the value attribute, as the original's value and onChange."

      validates :size, inclusion: { in: SIZES }
      validates :layout, inclusion: { in: LAYOUTS }
      validates :overflow, inclusion: { in: OVERFLOWS }

      part "astryx-component-tab-list",
           "The <nav> named by label: (a <div> with role: :tablist), holding the strip and, when it scrolls, its two arrows",
           states: {
             "data-size" => { condition: "always", values: SIZES.map(&:to_s) },
             "data-layout" => { condition: "always", values: LAYOUTS.map(&:to_s) },
             "data-overflow" => { condition: "always", values: %w[scroll visible] },
             "data-divider" => "set when divider: is true",
             "data-full-bleed" => "set when full_bleed: is true"
           }
      part "astryx-component-tab-list-strip", "The row of tabs, which scrolls sideways (role=\"tablist\" with role: :tablist)",
           states: {
             "data-overflow-start" => "set by the controller while tabs hide past the start edge, which then fades",
             "data-overflow-end" => "set by the controller while tabs hide past the end edge, which then fades"
           }
      part "astryx-component-tab-list-scroll-start", "The arrow that scrolls back, hidden from assistive technology, shown while tabs hide past the start"
      part "astryx-component-tab-list-scroll-end", "The arrow that scrolls on, hidden from assistive technology, shown while tabs hide past the end"
      part "astryx-component-tab-list-tab", "A tab: a <button>, an <a> with href:, or role=\"tab\" in a tablist",
           states: {
             "data-value" => "the tab's value:",
             "data-selected" => "set on the selected tab (aria-current=\"true\", or aria-selected=\"true\" in a tablist)"
           }
      part "astryx-component-tab-list-tab-hover", "The tab's hover and press layer under its content"
      part "astryx-component-tab-list-tab-icon", "The icon before the label, 14, 16 or 18px by size",
           states: { "data-icon-state" => { condition: "with selected_icon:", values: %w[rest selected] } }
      part "astryx-component-tab-list-tab-label", "The label and its semibold sizer in one cell, so selection never moves it"
      part "astryx-component-tab-list-tab-label-text", "The label's text"
      part "astryx-component-tab-list-tab-label-sizer", "The semibold copy that holds the label's width, hidden"
      part "astryx-component-tab-list-tab-end", "The tab's end content"
      part "astryx-component-tab-list-tab-indicator", "The 2px bar on the selected tab's bottom edge"
      part "astryx-component-tab-list-menu-chevron", "The menu trigger's chevron, turned up while the menu is open"
      part "astryx-component-tab-list-menu-option", "A menu row's icon and label"
      part "astryx-component-tab-list-menu-icon", "A menu row's icon, 16px in the muted colour"
      part "astryx-component-tab-list-menu-check", "The check at the chosen row's end, in the primary colour"

      # Reads the block first, which renders the tabs, and raises without one.
      # @api private
      def before_render
        ensure_content!
      end

      # The landmark (or plain wrapper) round the strip and its arrows.
      # @api private
      def call
        strip = element_tag(:div, content, **element_attributes(:strip, strip_attributes))
        arrows = [ arrow(:start), arrow(:end) ] if scrolls?
        element_tag(tablist? ? :div : :nav, safe_join([ strip, *arrows ]), **root_attributes)
      end

      # The root's layout as data, and the landmark's name and role.
      def root_attributes
        attrs = { "data-size" => size.to_s, "data-layout" => layout.to_s, "data-overflow" => scrolls? ? "scroll" : "visible" }
        attrs["data-divider"] = "true" if divider
        attrs["data-full-bleed"] = "true" if full_bleed
        unless tablist?
          attrs["aria-label"] = name
          attrs["role"] = role.to_s if role.present?
        end
        super(attrs)
      end

      # One tab. value: is matched against the list's value:; label: is its
      # text, or its accessible name alone with label_hidden: true. href:
      # makes it a link, except in a tablist, where panel_id: names the
      # panel it controls. icon: and selected_icon: are Lucide names or
      # markup drawn before the label, the second while it is selected.
      # disabled: true keeps it focusable but inert: no address, none of the
      # host's actions, passed over by the arrow keys. The block is its end
      # content.
      # @param value [String] the tab's value
      # @param label [String] the tab's text and accessible name
      # @param label_hidden [Boolean] only the icon and end content show
      # @param href [String, nil] the page's address (ignored in a tablist)
      # @param panel_id [String, nil] the panel's id, as aria-controls (a tablist only)
      # @param icon [Symbol, String, nil] a Lucide name or markup
      # @param selected_icon [Symbol, String, nil] the icon while selected
      # @param disabled [Boolean] focusable and inert
      # @param attributes [Hash] the tab's own attributes (id:, data:)
      # @return [ActiveSupport::SafeBuffer] the tab
      def tab(value:, label:, label_hidden: false, href: nil, panel_id: nil, icon: nil, selected_icon: nil, disabled: false,
              **attributes, &block)
        raise ArgumentError, "astryx_component_tab_list tab needs a label:" if label.blank?

        key = value.to_s
        selected = key == self.value.to_s
        link = href.present? && !tablist?
        own = { "data-value" => key, "tabindex" => selected ? "0" : "-1", "data-selected" => ("true" if selected),
                "aria-label" => (label if label_hidden) }
        own.merge!(pattern_attributes(selected, panel_id))
        own.merge!(action_attributes(link, href, disabled))
        host = disabled ? without_wiring(attributes) : attributes
        attrs = Poetry::Core::HTML::Attributes.merged(host, element_attributes(:tab, own.compact))
        body = tab_body(label: (label unless label_hidden), icon:, selected_icon:, end_content: (capture(&block) if block))
        element_tag(link ? :a : :button, body, **attrs.symbolize_keys)
      end

      # The original's TabMenu: a tab-shaped trigger opening a menu of more
      # tabs. Its trigger shows label: until one of options: is the list's
      # value, then that option's label, semibold, over the indicator. The
      # panel opens under it at its start with label: as a muted heading and
      # one radio row per option, the chosen one checked; choosing a row
      # selects its value. Not allowed in a tablist, which holds only tabs.
      # @param label [String] the trigger's text and the menu's heading
      # @param options [Array<Hash>] { value:, label:, icon: } for each row
      # @param attributes [Hash] the trigger's own attributes (data:); its id is the menu's
      # @return [ActiveSupport::SafeBuffer] the menu
      def menu(label:, options:, **attributes)
        raise ArgumentError, "astryx_component_tab_list menu cannot sit in a role: :tablist strip, which holds only tabs" if tablist?
        raise ArgumentError, "astryx_component_tab_list menu needs a label:" if label.blank?

        rows = Array(options).map { menu_option(it) }
        raise ArgumentError, "astryx_component_tab_list menu needs options:" if rows.empty?

        chosen = rows.find { it[:value] == value.to_s }
        dropdown = Poetry::Ui::DropdownMenu::Component.new(
          align: :start, side_offset: 0, loop: true, modal: false, class: "contents",
          content_class: "astryx-component-dropdown-menu #{css(:menu_panel)}"
        )
        render(dropdown) do |built|
          built.with_trigger(compose: true) { |wiring| menu_trigger(wiring, label, chosen, attributes) }
          built.with_label { label }
          built.with_radio_group(value: chosen&.dig(:value), aria: { label: }) do |group|
            rows.each { |row| group.with_radio_item(value: row[:value], text_value: row[:label]) { menu_row(row) } }
          end
          nil
        end
      end

      private

      def tablist? = role.to_s == "tablist"

      # The selection as the controller's value attribute; none without value:.
      def chosen_value = value&.to_s

      def scrolls? = overflow != :visible

      def name = label.presence || t("community.astryx_component_tab_list.label", default: "Tabs")

      # The strip carries the widget role and its name under the tabs pattern.
      def strip_attributes
        tablist? ? { "role" => "tablist", "aria-label" => name } : {}
      end

      # An arrow that scrolls the strip by most of its width: hidden until
      # the controller finds tabs past its edge, never a Tab stop, and
      # hidden from assistive technology, whose users move with the keys.
      def arrow(side)
        glyph = render(Poetry::Ui::Icon::Component.new(name: side == :start ? :"chevron-left" : :"chevron-right"))
        attrs = { "type" => "button", "tabindex" => "-1", "aria-hidden" => "true", "hidden" => true }
        element_tag(:button, glyph, **element_attributes(:"scroll_#{side}", attrs))
      end

      # The selection as the pattern states it: aria-selected and the panel
      # in a tablist, aria-current="true" (not "page") in the landmark.
      def pattern_attributes(selected, panel_id)
        return { "aria-current" => ("true" if selected) } unless tablist?

        { "role" => "tab", "aria-selected" => selected.to_s, "aria-controls" => panel_id.presence }
      end

      # A link with its address, a disabled link with none, or a button.
      def action_attributes(link, href, disabled)
        return { "type" => "button", "aria-disabled" => ("true" if disabled) } unless link
        return { "role" => "link", "aria-disabled" => "true" } if disabled

        { "href" => href }
      end

      # A disabled tab runs none of the host's actions or commands.
      def without_wiring(attributes)
        host = attributes.except(:command, :commandfor, "command", "commandfor", :onclick, "onclick")
        data = host[:data] || host["data"]
        return host unless data.is_a?(Hash)

        key = host.key?(:data) ? :data : "data"
        host.merge(key => data.except(:action, "action"))
      end

      # The hover layer, the icon (or the rest and selected pair), the
      # label, the end content and the indicator, in the original's order.
      def tab_body(label:, icon:, selected_icon:, end_content:)
        icons = if selected_icon
                  [ (icon_tag(icon, "rest") if icon), icon_tag(selected_icon, "selected") ]
        else
                  [ (icon_tag(icon) if icon) ]
        end
        safe_join([ hover_layer, *icons, (label_tag(label) if label),
                    (element_tag(:span, end_content, **element_attributes(:tab_end)) if end_content.present?),
                    indicator ].compact)
      end

      def hover_layer = element_tag(:span, "", **element_attributes(:tab_hover, { "aria-hidden" => "true" }))

      def indicator = element_tag(:span, "", **element_attributes(:tab_indicator, { "aria-hidden" => "true" }))

      # The icon's box: a Lucide name drawn by poetry_icon, or the host's
      # markup as given.
      def icon_tag(icon, state = nil)
        glyph = icon.is_a?(ActiveSupport::SafeBuffer) ? icon : render(Poetry::Ui::Icon::Component.new(name: icon))
        element_tag(:span, glyph, **element_attributes(:tab_icon, { "data-icon-state" => state }.compact))
      end

      # The label over a hidden semibold copy of itself, so the tab is as
      # wide selected as not.
      def label_tag(text)
        parts = [ element_tag(:span, text, **element_attributes(:tab_label_text)),
                  element_tag(:span, text, **element_attributes(:tab_label_sizer, { "aria-hidden" => "true" })) ]
        element_tag(:span, safe_join(parts), **element_attributes(:tab_label))
      end

      def menu_option(option)
        row = option.to_h.symbolize_keys
        raise ArgumentError, "astryx_component_tab_list menu options need value: and label:" if row[:value].nil? || row[:label].blank?

        { value: row[:value].to_s, label: row[:label].to_s, icon: row[:icon] }
      end

      # The menu's trigger, shaped as a tab: the dropdown's wiring, its own
      # label (or the chosen option's), a chevron, and the indicator shown
      # while an option is the value. It is a stop of the strip's arrows.
      def menu_trigger(wiring, label, chosen, attributes)
        own = { "type" => "button", "tabindex" => chosen ? "0" : "-1", "data-selected" => ("true" if chosen),
                "data-astryx-component-tab-list-menu" => label, "class" => css(:menu_trigger) }
        attrs = Poetry::Core::HTML::Attributes.merged(attributes.except(:id, "id"), flat(wiring), own.compact)
        chevron = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :"chevron-down")),
                              **element_attributes(:menu_chevron, { "aria-hidden" => "true" }))
        body = safe_join([ hover_layer, label_tag(chosen ? chosen[:label] : label), chevron, indicator ])
        element_tag(:button, body, **attrs.symbolize_keys)
      end

      # A menu row: its icon and label, then the check the chosen row shows.
      def menu_row(row)
        icon = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: row[:icon])), **element_attributes(:menu_icon)) if row[:icon]
        option = element_tag(:span, safe_join([ icon, row[:label] ].compact), **element_attributes(:menu_option))
        check = element_tag(:span, render(Poetry::Ui::Icon::Component.new(name: :check)),
                            **element_attributes(:menu_check, { "aria-hidden" => "true" }))
        safe_join([ option, check ])
      end

      # The composed trigger's wiring as flat attribute names.
      def flat(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{it}" }
        wiring.except(:data).transform_keys(&:to_s).merge(data)
      end
    end
  end
end
