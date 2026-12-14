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
    # nav.menu(label:, items:) is a bar item that opens a menu of rows with
    # an icon tile, a title and a description: Poetry's dropdown menu, which
    # also opens on hover. nav.mega_menu(label:) { |menu| ... } opens a wide
    # panel under the bar: a two-column grid of links (menu.item) and a
    # featured column (menu.with_featured { menu.featured_card(...) }), in
    # Poetry's popover. Both panels line up with the region they sit in.
    #
    # nav.with_heading_menu(size:) { |menu| menu.with_item(href:) { ... } }
    # gives the heading a menu, the original's NavHeadingMenu: a chevron
    # after the heading's name is the button of poetry_dropdown_menu and
    # its hit area covers the heading, so a click anywhere on it opens the
    # menu, and so does the pointer resting on it, while the heading's own
    # links stay links above it. The panel opens under the heading in the
    # dropdown restyle's look; size: sets its minimum width and each row's
    # padding.
    #
    # Adapted from Astryx's TopNav, TopNavItem, TopNavHeading, TopNavMenu,
    # TopNavMegaMenu, TopNavMegaMenuItem and TopNavMegaMenuFeaturedCard
    # (MIT, Copyright (c) 2026 Meta Platforms, Inc.),
    # https://github.com/meta/astryx, packages/core/src/TopNav/ and
    # NavMenu/NavHeadingMenu.tsx and NavHeadingMenuItem.tsx at v0.7.22, the
    # hover opening from hooks/useMenuHover.ts. The mobile bar and drawer
    # the original draws only inside its app shell are the app shell
    # port's (astryx-component-app-shell), below its breakpoint.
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
    # @example A menu and a mega menu among the pages
    #   <%= astryx_component_top_nav(label: "Main navigation") do |nav| %>
    #     <% nav.with_heading(heading: "DevTools", end_content: poetry_badge(variant: :secondary) { "Beta" }) %>
    #     <% nav.with_start_content do %>
    #       <%= nav.menu(label: "Tools", items: [
    #             { title: "Analytics", description: "View traffic", icon: :"chart-column", href: analytics_path }
    #           ]) %>
    #       <%= nav.mega_menu(label: "Products") do |menu| %>
    #         <%= menu.item(title: "Deploy", description: "Ship to production", icon: :rocket, href: deploy_path) %>
    #         <% menu.with_featured do %>
    #           <%= menu.featured_card(title: "What's New", link_label: "Read the changelog", link_href: changelog_path) %>
    #         <% end %>
    #       <% end %>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :astryx_component_top_nav

      # The original NavHeadingMenu's sizes: the panel's minimum width and
      # each row's padding.
      MENU_SIZES = %i[sm md lg].freeze

      # The regions a bar menu can sit in; its panel lines up with it.
      REGIONS = %i[start center end].freeze

      AGENT_RULES = [
        "Render page links with nav.item(label:, href:, selected:) inside with_start_content or with_center_content; " \
        "the block's own output is the start content when with_start_content is not given.",
        "with_heading(heading:, heading_href:) { logo } draws the product's heading; the block is its logo, and " \
        "end_content: sits at the heading's trailing edge.",
        "Mark the current page with selected: true, which sets aria-current=\"page\"; give each bar on a page its own label:.",
        "End content is the host's: icon buttons are poetry_button(variant: :ghost, size: :icon, label:).",
        "A heading menu is nav.with_heading_menu(size:) { |menu| menu.with_item(href:) { label } } beside with_heading; " \
        "its rows are poetry_dropdown_menu's (with_item, with_separator, with_label).",
        "A bar menu is nav.menu(label:, items: [{ title:, description:, icon:, href: }]); a wide panel of links is " \
        "nav.mega_menu(label:) { |menu| menu.item(...); menu.with_featured { menu.featured_card(...) } }. " \
        "Never hand-roll a hover menu in the bar."
      ].freeze

      # One controller per menu: the hover opening, the click that confirms
      # a hover's opening, and the pick that closes it.
      use_stimulus do
        on :hover do
          controller(:"community--astryx-component-top-nav") { register }
        end
      end

      renders_one :heading,
                  doc: "The product's heading at the bar's start: heading: (its name), heading_href:, superheading:, " \
                       "superheading_href:, subheading:, subheading_href:, logo_label: and end_content: (markup at the " \
                       "heading's trailing edge); the block is its logo.",
                  renders: lambda { |heading: nil, heading_href: nil, superheading: nil, superheading_href: nil,
                                     subheading: nil, subheading_href: nil, logo_label: nil, end_content: nil, &block|
                    @heading_options = { heading:, heading_href:, superheading:, superheading_href:, subheading:,
                                         subheading_href:, logo_label:, end_content: }.transform_values(&:presence)
                    @logo_block = block
                    nil
                  }
      renders_one :heading_menu,
                  doc: "The heading's menu: the block adds poetry_dropdown_menu's rows (menu.with_item(href:) { label }, " \
                       "with_separator, with_label); size: :sm, :md (the default) or :lg sets the panel's minimum " \
                       "width and each row's padding. It opens on a click and when the pointer rests on the " \
                       "heading. Needs with_heading.",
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
           states: { "data-center" => "set when the bar has center content, which keeps it at the bar's middle",
                     "data-astryx-component-top-nav-anchor" => "set when a mega menu opens under the bar: the " \
                                                               "key its panel is placed against" }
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
      part "astryx-component-top-nav-heading-end", "end_content: at the heading's trailing edge"
      part "astryx-component-top-nav-item", "A page link (<a>) or an action (<button>) from nav.item",
           states: {
             "data-selected" => "set on the current page, beside aria-current=\"page\"",
             "data-icon-only" => "set when the label names the item and only its icon shows"
           }
      part "astryx-component-top-nav-dropdown", "A bar menu from nav.menu: the wrapper of Poetry's dropdown menu, its " \
                                                "trigger (.astryx-component-top-nav-trigger) and its panel " \
                                                "(.astryx-component-top-nav-dropdown-panel)"
      part "astryx-component-top-nav-dropdown-tile", "A menu row's 40px icon tile"
      part "astryx-component-top-nav-dropdown-text", "A menu row's title and description"
      part "astryx-component-top-nav-dropdown-title", "A menu row's title"
      part "astryx-component-top-nav-dropdown-description", "A menu row's description"
      part "astryx-component-top-nav-mega-menu", "A mega menu from nav.mega_menu: the wrapper of Poetry's popover, its " \
                                                 "trigger (.astryx-component-top-nav-trigger) and its panel " \
                                                 "(.astryx-component-top-nav-mega-panel)"
      part "astryx-component-top-nav-mega-content", "The mega menu's role=group of links, named by its label, that " \
                                                    "scrolls when the window is short"
      part "astryx-component-top-nav-mega-items", "The two-column grid of the mega menu's items"
      part "astryx-component-top-nav-mega-featured", "The mega menu's muted featured column"
      part "astryx-component-top-nav-mega-item", "A mega menu item: an <a> with href:, else a <button>"
      part "astryx-component-top-nav-mega-tile", "A mega menu item's 40px icon tile"
      part "astryx-component-top-nav-mega-text", "A mega menu item's title and description"
      part "astryx-component-top-nav-mega-title", "A mega menu item's title"
      part "astryx-component-top-nav-mega-description", "A mega menu item's description"
      part "astryx-component-top-nav-featured-card", "The featured card: an image, a title, a description and a link"
      part "astryx-component-top-nav-featured-image", "The featured card's 140px image"
      part "astryx-component-top-nav-featured-body", "The featured card's text and link"
      part "astryx-component-top-nav-featured-title", "The featured card's title"
      part "astryx-component-top-nav-featured-description", "The featured card's description"
      part "astryx-component-top-nav-featured-link", "The featured card's link, with a trailing arrow"
      part "astryx-component-top-nav-featured-arrow", "The arrow after the featured card's link, mirrored right to left"

      # Reads the block first, which fills the slots; what it prints beside
      # them is the start content when with_start_content is not given.
      # @api private
      def before_render
        @region = :start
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

      # The landmark's name, whether the bar keeps a center region, and the
      # key a mega menu's panel is placed against.
      def root_attributes
        attrs = { "aria-label" => label }
        attrs["data-center"] = "true" if center?
        attrs["data-astryx-component-top-nav-anchor"] = @anchor_key if @anchor_key
        super(attrs)
      end

      # One item: a page link with href:, an action button without it. The
      # block is its icon, before the label. selected: marks the current
      # page; disabled: keeps the tab stop with aria-disabled and drops the
      # address and the host's wiring, so it does nothing; icon_only: hides
      # the label, which then names the item; body: is shown in place of the
      # label.
      # @param label [String] the item's text and accessible name
      # @param href [String, nil] the page's address
      # @param selected [Boolean] the current page
      # @param disabled [Boolean] shown at rest and inert
      # @param icon_only [Boolean] only the icon shows; needs the block
      # @param body [String, ActiveSupport::SafeBuffer, nil] the visible content in place of the label
      # @param target [String, nil] the link's target
      # @param rel [String, nil] the link's rel
      # @param attributes [Hash] the element's own attributes (id:, class:, data:)
      # @return [ActiveSupport::SafeBuffer] the item
      def item(label:, href: nil, selected: false, disabled: false, icon_only: false, body: nil, target: nil, rel: nil,
               **attributes, &block)
        raise ArgumentError, "astryx_component_top_nav item icon_only: needs an icon block" if icon_only && !block

        icon = capture(&block) if block
        shown = safe_join([ icon, (body.presence || label unless icon_only) ].compact)
        own = { "data-selected" => ("true" if selected), "data-icon-only" => ("true" if icon_only),
                "aria-current" => ("page" if selected), "aria-label" => (label if icon_only) }
        tag_name = href.present? ? :a : :button
        own.merge!(item_action(tag_name, href:, disabled:, target:, rel:))
        host = disabled ? without_wiring(attributes) : attributes
        attrs = Poetry::Core::HTML::Attributes.merged(host, element_attributes(:item, own.compact))
        element_tag(tag_name, shown, **attrs.symbolize_keys)
      end

      # A bar item that opens a menu, the original's TopNavMenu: the trigger
      # is a <button> in the item's look with a chevron after its label, and
      # the panel is Poetry's dropdown menu, named by the label, its rows a
      # 40px icon tile, a title and a description. It opens on a click, on
      # Enter, Space or ArrowDown, and delay: ms after the pointer comes to
      # rest on it; it closes hide_delay: ms after the pointer leaves both
      # the trigger and the panel. The arrows wrap, a typed first letter
      # moves to its row, a keyboard or touch pick closes it, and Escape
      # closes it and returns focus to the trigger. The panel lines up with
      # the region it sits in.
      # @param label [String] the trigger's words and the menu's name
      # @param items [Array<Hash>] each row: title:, description:, icon: (a Lucide name or markup), href:
      #   (a link; without it the row is a role=menuitem for the host's data: { action: }),
      #   close_on_select: false (a pick keeps it open), and the row's own attributes
      # @param delay [Integer] ms the pointer rests on the trigger before it opens
      # @param hide_delay [Integer] ms after the pointer leaves before it closes
      # @param attributes [Hash] the trigger's own attributes
      # @return [ActiveSupport::SafeBuffer] the menu
      def menu(label:, items:, delay: 150, hide_delay: 200, **attributes)
        raise ArgumentError, "astryx_component_top_nav menu needs items: [{ title: ... }]" unless items.is_a?(Array) && items.any?

        dropdown = Poetry::Ui::DropdownMenu::Component.new(
          align: region_align, loop: true, modal: false, class: "contents",
          content_class: "astryx-component-dropdown-menu #{css(:dropdown_panel)}"
        )
        built_menu = render(dropdown) do |built|
          built.with_trigger(compose: true) { |wiring| menu_trigger(wiring, label, attributes) }
          items.each { |row| dropdown_row(built, row.to_h.symbolize_keys) }
          nil
        end
        element_tag(:div, built_menu, **element_attributes(:dropdown, hover_values(delay, hide_delay), stimulus: :hover))
      end

      # A bar item that opens a wide panel of links under the bar, the
      # original's TopNavMegaMenu: the trigger is the menu's, and the panel
      # is Poetry's popover holding a role=group named by the label, placed
      # under the whole bar and lined up with the region the trigger sits
      # in. The block's output is the panel's two-column grid (menu.item)
      # and menu.with_featured { } its muted featured column. It opens and
      # closes as nav.menu does; the arrows move between its links, and a
      # keyboard or touch pick closes it. content_class: adds classes to the
      # panel beside its own: Poetry moves the panel to body while it is
      # open, so a page sizes its grid and featured column from that class.
      # @param label [String] the trigger's words and the panel's name
      # @param delay [Integer] ms the pointer rests on the trigger before it opens
      # @param hide_delay [Integer] ms after the pointer leaves before it closes
      # @param content_class [String, nil] classes added to the panel, beside astryx-component-top-nav-mega-panel
      # @param attributes [Hash] the trigger's own attributes
      # @yieldparam menu [MegaMenu] item(...), featured_card(...) and with_featured { }
      # @return [ActiveSupport::SafeBuffer] the mega menu
      def mega_menu(label:, delay: 150, hide_delay: 250, content_class: nil, **attributes, &block)
        raise ArgumentError, "astryx_component_top_nav mega_menu needs a block of items: menu.item(...)" unless block

        builder = MegaMenu.new(self)
        grid = capture(builder, &block)
        featured = capture(&builder.featured_block) if builder.featured_block
        panel_class = [ css(:mega_panel), content_class.presence ].compact.join(" ")
        popover = Poetry::Ui::Popover::Component.new(
          align: region_align, side_offset: 0, avoid_collisions: false, label:, class: "contents",
          content_class: panel_class, data: { "poetry--core--popper-anchor-value" => anchor_selector }
        )
        built_menu = render(popover) do |pop|
          pop.with_trigger(compose: true) { |wiring| menu_trigger(wiring, label, attributes) }
          mega_content(label, grid, featured)
        end
        element_tag(:div, built_menu, **element_attributes(:mega_menu, hover_values(delay, hide_delay), stimulus: :hover))
      end

      # One link of a mega menu, the original's TopNavMegaMenuItem: a 40px
      # tile holding the icon in the muted colour, then a semibold title
      # over a muted description. Call it as menu.item inside mega_menu.
      # @param title [String] the item's title
      # @param description [String, nil] the line under it
      # @param icon [Symbol, String, ActiveSupport::SafeBuffer, nil] a Lucide name drawn at 20px, or markup
      # @param href [String, nil] the link's address; without it a <button> for the host's data: { action: }
      # @param close_on_select [Boolean] false keeps the panel open after a keyboard or touch pick
      # @param attributes [Hash] the element's own attributes
      # @return [ActiveSupport::SafeBuffer] the item
      def mega_menu_item(title:, description: nil, icon: nil, href: nil, close_on_select: true, **attributes)
        own = href.present? ? { "href" => href } : { "type" => "button" }
        own["data-astryx-component-top-nav-keep-open"] = "" unless close_on_select
        tile = element_tag(:span, icon_markup(icon, :mega_icon), **element_attributes(:mega_tile)) if icon.present?
        text = row_text(title, description, :mega_text, :mega_title, :mega_description)
        attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:mega_item, own), attributes)
        element_tag(href.present? ? :a : :button, safe_join([ tile, text ].compact), **attrs.symbolize_keys)
      end

      # The standard featured card, the original's
      # TopNavMegaMenuFeaturedCard: an optional 140px image (decorative
      # without image_alt:), a title, a description and a link with a
      # trailing arrow; the block adds content below. Call it as
      # menu.featured_card inside menu.with_featured.
      # @param title [String] the card's title
      # @param description [String, nil] the text under it
      # @param image [String, nil] the image's address
      # @param image_alt [String, nil] the image's text; without it the image is decorative
      # @param link_label [String, nil] the link's words
      # @param link_href [String, nil] the link's address
      # @param attributes [Hash] the card's own attributes
      # @return [ActiveSupport::SafeBuffer] the card
      def mega_menu_featured_card(title:, description: nil, image: nil, image_alt: nil, link_label: nil, link_href: nil,
                                  **attributes, &block)
        extra = capture(&block) if block
        body = safe_join([ element_tag(:span, title, **element_attributes(:featured_title)),
                           (element_tag(:span, description, **element_attributes(:featured_description)) if description.present?),
                           featured_link(link_label, link_href), extra ].compact)
        attrs = Poetry::Core::HTML::Attributes.merged(element_attributes(:featured_card), attributes)
        element_tag(:div, safe_join([ featured_image(image, image_alt),
                                      element_tag(:div, body, **element_attributes(:featured_body)) ].compact),
                    **attrs.symbolize_keys)
      end

      # What mega_menu's block is handed: the items and featured card it
      # draws, and the featured column it fills.
      class MegaMenu
        # The featured column's block, once with_featured is given.
        # @return [Proc, nil]
        attr_reader :featured_block

        # @param nav [Component] the bar that draws the parts
        def initialize(nav)
          @nav = nav
        end

        # One link of the grid (see Component#mega_menu_item).
        # @return [ActiveSupport::SafeBuffer]
        def item(**) = @nav.mega_menu_item(**)

        # The standard featured card (see Component#mega_menu_featured_card).
        # @return [ActiveSupport::SafeBuffer]
        def featured_card(**, &) = @nav.mega_menu_featured_card(**, &)

        # The featured column at the panel's end: the block's output.
        # @return [nil]
        def with_featured(&block)
          @featured_block = block
          nil
        end
      end

      private

      def center? = center_content?

      # The block's own output when no start slot is given; the slot wins,
      # as the original's startContent wins over its children.
      def start_body
        return start_content.to_s if start_content?

        @loose_content.presence
      end

      # Each region is drawn with its own name current, so a menu inside it
      # lines its panel up with it.
      def left_section
        @region = :start
        parts = [ (element_tag(:div, heading_tag, **heading_region_attributes) if @heading_options),
                  (element_tag(:div, start_body, **element_attributes(:start)) if start_body) ].compact
        element_tag(:div, safe_join(parts), **element_attributes(:left))
      end

      # With a menu, the heading region carries the hover controller: the
      # menu opens as soon as the pointer comes onto the heading.
      def heading_region_attributes
        return element_attributes(:heading) unless @heading_menu

        element_attributes(:heading, hover_values(0, 200), stimulus: :hover)
      end

      def center_region
        return unless center?

        @region = :center
        element_tag(:div, center_content.to_s, **element_attributes(:center))
      end

      # With center content the right section always renders, so the start
      # and end sections share the free width and the center stays in the
      # middle; without it the end region renders only when it has content.
      def end_region
        return unless center? || end_content?

        @region = :end
        element_tag(:div, end_content.to_s, **element_attributes(:end))
      end

      # A menu's panel lines up with the region its trigger sits in.
      def region_align = REGIONS.include?(@region) ? @region : :start

      # The hover controller's delays.
      def hover_values(delay, hide_delay)
        { "data-community--astryx-component-top-nav-delay-value" => Integer(delay).to_s,
          "data-community--astryx-component-top-nav-hide-delay-value" => Integer(hide_delay).to_s }
      end

      # The bar a mega menu's panel is placed against, found by its key.
      def anchor_selector
        @anchor_key ||= poetry_instance_id("astryx-component-top-nav")
        %([data-astryx-component-top-nav-anchor="#{@anchor_key}"])
      end

      # A menu's trigger: a <button> in the item's look, its label then a
      # chevron, carrying the dropdown's or the popover's wiring.
      def menu_trigger(wiring, label, attributes)
        own = element_attributes(:trigger, { "type" => "button" })
        attrs = Poetry::Core::HTML::Attributes.merged(own, attributes, flat(wiring))
        chevron = render(Poetry::Ui::Icon::Component.new(name: :"chevron-down", class: css(:trigger_chevron)))
        element_tag(:button, safe_join([ label, chevron ]), **attrs.symbolize_keys)
      end

      # One row of a bar menu: an icon tile, always drawn, then the title
      # and the description. Poetry keeps the menu open on any pick; the
      # controller closes it on a keyboard or touch pick, as the original.
      def dropdown_row(built, row)
        title = row.delete(:title).presence
        raise ArgumentError, "astryx_component_top_nav menu items need title:" unless title

        description = row.delete(:description)
        icon = row.delete(:icon)
        href = row.delete(:href)
        keep = row.delete(:close_on_select) == false
        row[:href] = href if href.present?
        row["data-astryx-component-top-nav-keep-open"] = "" if keep
        tile = element_tag(:span, icon_markup(icon, :dropdown_icon), **element_attributes(:dropdown_tile))
        text = row_text(title, description, :dropdown_text, :dropdown_title, :dropdown_description)
        built.with_item(close_on_select: false, text_value: title, **row) { safe_join([ tile, text ]) }
      end

      # A row's title over its description.
      def row_text(title, description, part, title_part, description_part)
        lines = [ element_tag(:span, title, **element_attributes(title_part)),
                  (element_tag(:span, description, **element_attributes(description_part)) if description.present?) ]
        element_tag(:span, safe_join(lines.compact), **element_attributes(part))
      end

      # An icon by its Lucide name, or the host's markup as it is.
      def icon_markup(icon, part)
        return if icon.blank?
        return icon if icon.respond_to?(:html_safe?) && icon.html_safe?

        render(Poetry::Ui::Icon::Component.new(name: icon.to_s.to_sym, class: css(part)))
      end

      # The mega menu's panel: a role=group named by its label, holding the
      # grid of items and the featured column.
      def mega_content(label, grid, featured)
        columns = [ (element_tag(:div, grid, **element_attributes(:mega_items)) if grid.present?),
                    (element_tag(:div, featured, **element_attributes(:mega_featured)) if featured.present?) ]
        element_tag(:div, safe_join(columns.compact),
                    **element_attributes(:mega_content, { "role" => "group", "aria-label" => label }))
      end

      # The card's image: decorative without image_alt:, as the original's.
      def featured_image(image, alt)
        return if image.blank?

        own = alt.present? ? { "alt" => alt } : { "alt" => "", "role" => "presentation", "aria-hidden" => "true" }
        element_tag(:img, **element_attributes(:featured_image, own.merge("src" => image)).symbolize_keys)
      end

      # The card's link, its arrow pointing to the inline end.
      def featured_link(label, href)
        return unless label.present? && href.present?

        arrow = element_tag(:span, "→", **element_attributes(:featured_arrow, { "aria-hidden" => "true" }))
        element_tag(:a, safe_join([ label, " ", arrow ]), **element_attributes(:featured_link, { "href" => href }))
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
      # line, or plain text. end_content: follows the text.
      def heading_tag
        options = @heading_options
        logo = capture(&@logo_block) if @logo_block
        return menu_heading(logo, options) if @heading_menu
        return logo_only_heading(logo, options) unless options[:heading]

        if options[:heading_href] && !options[:superheading_href] && !options[:subheading_href]
          attrs = { "href" => options[:heading_href], "data-link" => "true", "data-columns" => columns(logo, "text") }
          return element_tag(:a, safe_join([ logo_tag(logo), text_column(options), heading_end(options) ].compact),
                             **element_attributes(:heading_content, attrs))
        end

        linked = options[:superheading_href] || options[:subheading_href]
        attrs = { "data-columns" => columns(logo, linked ? "links" : "text") }
        element_tag(:div, safe_join([ logo_tag(logo, linked && options), text_column(options, linked:), heading_end(options) ].compact),
                    **element_attributes(:heading_content, attrs))
      end

      # end_content: at the heading's trailing edge.
      def heading_end(options)
        element_tag(:span, options[:end_content], **element_attributes(:heading_end)) if options[:end_content]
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
      # the logo, lines with an address and end_content: stay above that
      # area. The panel is placed against the whole heading, under it, at
      # its start. The heading is where the pointer opens it.
      def menu_heading(logo, options)
        linked = options[:heading_href] || options[:superheading_href] || options[:subheading_href]
        size_class = css(:"menu_#{@heading_menu[:size]}")
        dropdown = Poetry::Ui::DropdownMenu::Component.new(
          align: :start, loop: true, modal: false, class: "contents",
          content_class: "astryx-component-dropdown-menu #{css(:menu)} #{size_class}"
        )
        render(dropdown) do |built|
          built.with_trigger(compose: true) do |wiring|
            trigger = flat(wiring)
            anchor = trigger.extract!("data-poetry--core--popper-target")
            attrs = { "data-menu" => "true", "data-columns" => columns(logo, "menu"),
                      "data-astryx-component-top-nav-hover" => "" }.merge(anchor)
            element_tag(:div, safe_join([ logo_tag(logo, (options if linked)), menu_text_column(options, trigger),
                                          heading_end(options) ].compact),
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
