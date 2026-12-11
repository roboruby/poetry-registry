# frozen_string_literal: true

module Community
  module AstryxComponentTopNav
    # A navigation bar for an application's header: a <nav> landmark with
    # the product's heading at its start (a logo, a name, and optional
    # lines above and below it), start content after the heading (the
    # page links), optional center content held at the bar's middle, and
    # end content at its end (search, notifications, a profile button).
    # The regions wrap to a second line when they do not fit one row.
    #
    # nav.item(label:, href:, selected:) renders one page link in muted
    # label text; the hover tint shows where the pointer hovers, and the
    # current page reads in the foreground, semibold, on the neutral fill,
    # with aria-current="page". Without href: the item is a button for an
    # action. Each region carries its own data-slot, so a shell can hide
    # the start and center regions on a narrow window and add a menu
    # toggle after the end.
    #
    # nav.with_heading_menu(size:) { |menu| menu.with_item(href:) { ... } }
    # gives the heading a menu, the original's NavHeadingMenu: a chevron
    # after the heading's name is the button of poetry_dropdown_menu and
    # its hit area covers the heading, so a click anywhere on the heading
    # opens the menu, while the heading's own links stay links above it.
    # The panel opens under the heading in the dropdown restyle's look;
    # size: sets its minimum width and each row's padding.
    #
    # Adapted from Astryx's TopNav, TopNavItem and TopNavHeading (MIT,
    # Copyright (c) 2026 Meta Platforms, Inc.), https://github.com/meta/astryx,
    # packages/core/src/TopNav/TopNav.tsx, TopNavItem.tsx and
    # TopNavHeading.tsx, and NavMenu/NavHeadingMenu.tsx and
    # NavHeadingMenuItem.tsx at v0.7.22. The heading's end content, and the
    # mobile bar and drawer the original draws only inside its app shell,
    # are not ported.
    #
    # @example A product's bar with its pages and three icon buttons
    #   <%= astryx_component_top_nav(label: "Main navigation") do |nav| %>
    #     <% nav.with_heading(heading: "My App", heading_href: root_path) { poetry_icon(name: :box) } %>
    #     <% nav.with_start_content do %>
    #       <%= nav.item(label: "Home", href: root_path, selected: current_page?(root_path)) %>
    #       <%= nav.item(label: "Products", href: products_path, selected: current_page?(products_path)) %>
    #     <% end %>
    #     <% nav.with_end_content do %>
    #       <%= poetry_button(variant: :ghost, size: :icon, label: "Search") { poetry_icon(name: :search) } %>
    #     <% end %>
    #   <% end %>
    # @example The pages at the bar's middle, an item with an icon
    #   <%= astryx_component_top_nav do |nav| %>
    #     <% nav.with_center_content do %>
    #       <%= nav.item(label: "Dashboard", href: dashboard_path, selected: true) { poetry_icon(name: :house) } %>
    #     <% end %>
    #   <% end %>
    # @example A heading that opens a menu of the product's pages
    #   <%= astryx_component_top_nav(label: "Main navigation") do |nav| %>
    #     <% nav.with_heading(heading: "Acme Platform") { poetry_icon(name: :"layout-grid") } %>
    #     <% nav.with_heading_menu(size: :lg) do |menu| %>
    #       <% menu.with_item(href: dashboard_path) { "Dashboard" } %>
    #       <% menu.with_item(href: settings_path) { "Settings" } %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_top_nav

      # The original NavHeadingMenu's sizes: the panel's minimum width and
      # each row's padding.
      MENU_SIZES = %i[sm md lg].freeze

      AGENT_RULES = [
        "Render page links with nav.item(label:, href:, selected:) inside with_start_content or with_center_content; " \
        "the block's own output is the start content when with_start_content is not given.",
        "with_heading(heading:, heading_href:) { logo } draws the product's heading; the block is its logo.",
        "Mark the current page with selected: true, which sets aria-current=\"page\"; give each bar on a page its own label:.",
        "End content is the host's: icon buttons are poetry_button(variant: :ghost, size: :icon, label:).",
        "A heading menu is nav.with_heading_menu(size:) { |menu| menu.with_item(href:) { label } } beside with_heading; " \
        "its rows are poetry_dropdown_menu's (with_item, with_separator, with_label)."
      ].freeze

      renders_one :heading,
                  doc: "The product's heading at the bar's start: heading: (its name), heading_href:, superheading:, " \
                       "superheading_href:, subheading:, subheading_href: and logo_label:; the block is its logo.",
                  renders: lambda { |heading: nil, heading_href: nil, superheading: nil, superheading_href: nil,
                                     subheading: nil, subheading_href: nil, logo_label: nil, &block|
                    @heading_options = { heading:, heading_href:, superheading:, superheading_href:, subheading:,
                                         subheading_href:, logo_label: }.transform_values(&:presence)
                    @logo_block = block
                    nil
                  }
      renders_one :heading_menu,
                  doc: "The heading's menu: the block adds poetry_dropdown_menu's rows (menu.with_item(href:) { label }, " \
                       "with_separator, with_label); size: :sm, :md (the default) or :lg sets the panel's minimum " \
                       "width and each row's padding. Needs with_heading.",
                  renders: lambda { |size: :md, &block|
                    @heading_menu = { size: size.to_s.to_sym, block: }
                    nil
                  }
      renders_one :start_content, doc: "After the heading, at the bar's start: the page links (nav.item) or breadcrumbs."
      renders_one :center_content,
                  doc: "At the bar's middle while the regions fit one row: tabs, a search field or the page links."
      renders_one :end_content, doc: "At the bar's end: search, icon buttons, a profile menu."

      option :label, :string, default: "Top navigation", doc: "The navigation landmark's accessible name."

      part "astryx-component-top-nav", "The <nav> landmark, named by label:",
           states: { "data-center" => "set when the bar has center content, which keeps it at the bar's middle" }
      part "astryx-component-top-nav-left", "The original's left section: the heading region, then the start region"
      part "astryx-component-top-nav-heading", "The heading region, holding the heading"
      part "astryx-component-top-nav-start", "The start content region"
      part "astryx-component-top-nav-center", "The center content region"
      part "astryx-component-top-nav-end", "The end content region at the bar's end (with center content, the right section)"
      part "astryx-component-top-nav-heading-content", "The heading: a <div>, or an <a> when the whole heading is one link; " \
                                                       "with a menu, the <div> the panel is placed against",
           states: {
             "data-columns" => { condition: "with heading text or a menu",
                                 values: %w[logo-text text logo-links links logo-menu menu] },
             "data-link" => "set when the whole heading is one link",
             "data-menu" => "set when the heading has a menu: its chevron (.astryx-component-top-nav-heading-chevron, " \
                            "the dropdown's trigger) covers the heading's free area"
           }
      part "astryx-component-top-nav-heading-logo", "The logo before the text: a <span>, or an <a> to heading_href: beside other links"
      part "astryx-component-top-nav-heading-text", "The column of the superheading, the heading and the subheading"
      part "astryx-component-top-nav-heading-superheading", "The line above the heading"
      part "astryx-component-top-nav-heading-row", "With a menu, the heading's text and the chevron after it"
      part "astryx-component-top-nav-heading-title", "The heading's text; with a menu and heading_href:, an <a>"
      part "astryx-component-top-nav-heading-subheading", "The line below the heading"
      part "astryx-component-top-nav-item", "A page link (<a>) or an action (<button>) from nav.item",
           states: {
             "data-selected" => "set on the current page, beside aria-current=\"page\"",
             "data-icon-only" => "set when the label names the item and only its icon shows"
           }

      # Reads the block first, which fills the slots; what it prints beside
      # them is the start content when with_start_content is not given.
      # @api private
      def before_render
        @loose_content = content
        check_heading_menu if @heading_menu
        return unless @heading_options
        return if @heading_options[:heading] || @logo_block || @heading_menu

        raise ArgumentError, "astryx_component_top_nav with_heading needs heading: or a logo block"
      end

      # The bar: the left section (heading and start content), the center,
      # then the end content.
      # @api private
      def call
        element_tag(:nav, safe_join([ left_section, center_region, end_region ].compact), **root_attributes)
      end

      # The landmark's name, and whether the bar keeps a center region.
      def root_attributes
        attrs = { "aria-label" => label }
        attrs["data-center"] = "true" if center?
        super(attrs)
      end

      # One item: a page link with href:, an action button without it. The
      # block is its icon, before the label. selected: marks the current
      # page; disabled: keeps the tab stop with aria-disabled and drops the
      # address and the host's wiring, so it does nothing; icon_only: hides
      # the label, which then names the item.
      # @param label [String] the item's text and accessible name
      # @param href [String, nil] the page's address
      # @param selected [Boolean] the current page
      # @param disabled [Boolean] shown at rest and inert
      # @param icon_only [Boolean] only the icon shows; needs the block
      # @param target [String, nil] the link's target
      # @param rel [String, nil] the link's rel
      # @param attributes [Hash] the element's own attributes (id:, class:, data:)
      # @return [ActiveSupport::SafeBuffer] the item
      def item(label:, href: nil, selected: false, disabled: false, icon_only: false, target: nil, rel: nil, **attributes, &block)
        raise ArgumentError, "astryx_component_top_nav item icon_only: needs an icon block" if icon_only && !block

        icon = capture(&block) if block
        body = safe_join([ icon, (label unless icon_only) ].compact)
        own = { "data-selected" => ("true" if selected), "data-icon-only" => ("true" if icon_only),
                "aria-current" => ("page" if selected), "aria-label" => (label if icon_only) }
        tag_name = href.present? ? :a : :button
        own.merge!(item_action(tag_name, href:, disabled:, target:, rel:))
        host = disabled ? without_wiring(attributes) : attributes
        attrs = Poetry::Core::HTML::Attributes.merged(host, element_attributes(:item, own.compact))
        element_tag(tag_name, body, **attrs.symbolize_keys)
      end

      private

      def center? = center_content?

      # The block's own output when no start slot is given; the slot wins,
      # as the original's startContent wins over its children.
      def start_body
        return start_content.to_s if start_content?

        @loose_content.presence
      end

      def left_section
        parts = [ (element_tag(:div, heading_tag, **element_attributes(:heading)) if @heading_options),
                  (element_tag(:div, start_body, **element_attributes(:start)) if start_body) ].compact
        element_tag(:div, safe_join(parts), **element_attributes(:left))
      end

      def center_region
        element_tag(:div, center_content.to_s, **element_attributes(:center)) if center?
      end

      # With center content the right section always renders, so the start
      # and end sections share the free width and the center stays in the
      # middle; without it the end region renders only when it has content.
      def end_region
        return element_tag(:div, end_content.to_s, **element_attributes(:end)) if center?

        element_tag(:div, end_content.to_s, **element_attributes(:end)) if end_content?
      end

      # A link with its address, or a disabled link with none and a tab
      # stop; a button, aria-disabled when disabled.
      def item_action(tag_name, href:, disabled:, target:, rel:)
        return { "type" => "button", "aria-disabled" => ("true" if disabled) } if tag_name == :button
        return { "role" => "link", "aria-disabled" => "true", "tabindex" => "0" } if disabled

        { "href" => href, "target" => target, "rel" => rel }
      end

      # A disabled item runs none of the host's actions or commands.
      def without_wiring(attributes)
        host = attributes.except(:command, :commandfor, "command", "commandfor")
        data = host[:data] || host["data"]
        return host unless data.is_a?(Hash)

        key = host.key?(:data) ? :data : "data"
        host.merge(key => data.except(:action, "action"))
      end

      # The heading in the original's four forms: a logo alone, one link
      # round the whole heading, independent links for the logo and each
      # line, or plain text.
      def heading_tag
        options = @heading_options
        logo = capture(&@logo_block) if @logo_block
        return menu_heading(logo, options) if @heading_menu
        return logo_only_heading(logo, options) unless options[:heading]

        if options[:heading_href] && !options[:superheading_href] && !options[:subheading_href]
          attrs = { "href" => options[:heading_href], "data-link" => "true", "data-columns" => columns(logo, "text") }
          return element_tag(:a, safe_join([ logo_tag(logo), text_column(options) ].compact),
                             **element_attributes(:heading_content, attrs))
        end

        linked = options[:superheading_href] || options[:subheading_href]
        attrs = { "data-columns" => columns(logo, linked ? "links" : "text") }
        element_tag(:div, safe_join([ logo_tag(logo, linked && options), text_column(options, linked:) ].compact),
                    **element_attributes(:heading_content, attrs))
      end

      # A logo with no text: a link named by logo_label: with an address.
      def logo_only_heading(logo, options)
        inner = logo_tag(logo)
        return element_tag(:div, inner, **element_attributes(:heading_content)) unless options[:heading_href]

        attrs = { "href" => options[:heading_href], "aria-label" => options[:logo_label], "data-link" => "true" }
        element_tag(:a, inner, **element_attributes(:heading_content, attrs.compact))
      end

      def columns(logo, text) = logo ? "logo-#{text}" : text

      # The logo's box; beside other links, a link to heading_href: named by
      # logo_label: or the heading.
      def logo_tag(logo, link_options = nil)
        return unless logo
        return element_tag(:span, logo, **element_attributes(:heading_logo)) unless link_options && link_options[:heading_href]

        attrs = { "href" => link_options[:heading_href], "aria-label" => link_options[:logo_label] || link_options[:heading] }
        element_tag(:a, logo, **element_attributes(:heading_logo, attrs))
      end

      # The superheading, the heading and the subheading; beside other
      # links each line with an address is its own link.
      def text_column(options, linked: false)
        lines = [ line(:superheading, options[:superheading], (options[:superheading_href] if linked)),
                  title_line(options, linked),
                  line(:subheading, options[:subheading], (options[:subheading_href] if linked)) ]
        element_tag(:span, safe_join(lines.compact), **element_attributes(:heading_text))
      end

      # A supporting line: secondary text, or an extra-small secondary link.
      def line(part, text, href)
        return unless text
        return element_tag(:span, text, **element_attributes(:"heading_#{part}")) unless href

        render(Community::AstryxComponentLink::Component.new(href:, color: :secondary, size: :xsm)) { text }
      end

      # The heading's text, or, beside other links, a semibold body link in
      # the foreground, as the original's Link draws it.
      def title_line(options, linked)
        text = options[:heading]
        return element_tag(:span, text, **element_attributes(:heading_title)) unless linked && options[:heading_href]

        render(Community::AstryxComponentLink::Component.new(href: options[:heading_href], color: :primary, weight: :semibold)) { text }
      end

      def check_heading_menu
        raise ArgumentError, "astryx_component_top_nav with_heading_menu needs with_heading" unless @heading_options
        raise ArgumentError, "astryx_component_top_nav with_heading_menu needs a block of rows" unless @heading_menu[:block]
        return if MENU_SIZES.include?(@heading_menu[:size])

        raise ArgumentError, "astryx_component_top_nav with_heading_menu size: must be one of #{MENU_SIZES.inspect}"
      end

      # The heading with a menu, as the original's TopNavHeading draws it:
      # the chevron after the name is the dropdown's button, and its hit
      # area covers the heading, so a click anywhere on it opens the menu;
      # the logo and lines with an address stay links above that area. The
      # panel is placed against the whole heading, under it, at its start.
      def menu_heading(logo, options)
        linked = options[:heading_href] || options[:superheading_href] || options[:subheading_href]
        size_class = css(:"menu_#{@heading_menu[:size]}")
        dropdown = Poetry::Ui::DropdownMenu::Component.new(
          align: :start, loop: true, class: "contents",
          content_class: "astryx-component-dropdown-menu #{css(:menu)} #{size_class}"
        )
        render(dropdown) do |built|
          built.with_trigger(compose: true) do |wiring|
            trigger = flat(wiring)
            anchor = trigger.extract!("data-poetry--core--popper-target")
            attrs = { "data-menu" => "true", "data-columns" => columns(logo, "menu") }.merge(anchor)
            element_tag(:div, safe_join([ logo_tag(logo, (options if linked)), menu_text_column(options, trigger) ].compact),
                        **element_attributes(:heading_content, attrs))
          end
          capture(built, &@heading_menu[:block])
          nil
        end
      end

      # The lines of a heading with a menu: a line with an address is a
      # link, the name is a link to heading_href: in the heading's own type,
      # and the chevron follows the name.
      def menu_text_column(options, trigger)
        name = options[:heading]
        title = menu_title(name, options[:heading_href]) if name
        row = element_tag(:span, safe_join([ title, chevron_button(trigger, name) ].compact), **element_attributes(:heading_row))
        lines = [ line(:superheading, options[:superheading], options[:superheading_href]), row,
                  line(:subheading, options[:subheading], options[:subheading_href]) ]
        element_tag(:span, safe_join(lines.compact), **element_attributes(:heading_text))
      end

      # The name beside a menu: text, or a link to heading_href: in the
      # heading's own type, as the original's mixed heading draws it.
      def menu_title(name, href)
        return element_tag(:span, name, **element_attributes(:heading_title)) unless href

        element_tag(:a, name, **element_attributes(:heading_title, { "href" => href }))
      end

      # The menu's button: a 28px chevron named "<heading>, Open menu", as
      # the original's, carrying the dropdown's trigger wiring.
      def chevron_button(trigger, name)
        label = name ? phrase(:open_menu, "%{heading}, Open menu", heading: name) : phrase(:open_menu_bare, "Open menu")
        own = element_attributes(:heading_chevron, { "type" => "button", "aria-label" => label })
        attrs = Poetry::Core::HTML::Attributes.merged(own, trigger)
        glyph = render(Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: css(:heading_chevron_glyph)))
        element_tag(:button, glyph, **attrs.symbolize_keys)
      end

      # The composed trigger's wiring as flat attribute names.
      def flat(wiring)
        data = wiring.fetch(:data, {}).transform_keys { "data-#{_1}" }
        wiring.except(:data).transform_keys(&:to_s).merge(data)
      end

      def phrase(key, fallback, **values) = t("community.astryx_component_top_nav.#{key}", default: fallback, **values)
    end
  end
end
