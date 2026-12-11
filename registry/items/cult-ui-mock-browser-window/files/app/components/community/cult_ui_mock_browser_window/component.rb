# frozen_string_literal: true

module Community
  module CultUiMockBrowserWindow
    # A browser window drawn round the content block, for showing a page
    # inside a mockup: a header with three window lights and, with
    # header_style: :full, an address bar showing url:; a sidebar of
    # navigation items on any side; and the content block in the main
    # area. variant: picks the look (generic, chrome or safari) and size:
    # the window's height and widest width. The window fades out over its
    # lower half.
    #
    # Every look is drawn on the server from data attributes on the root
    # (data-variant, data-header-style, data-size, data-show-sidebar,
    # data-sidebar-position), so the window renders right with no
    # JavaScript. With an id:, a control on the page that names the
    # window and an option changes it at once, and a button with
    # command: "--configure" sets several options together.
    #
    # Adapted from cult-ui's mock-browser-window (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original's theme: option is left out (its three looks are the same
    # classes), and so are the Windows-style controls, which no variant
    # reaches.
    #
    # @example A dashboard in a Chrome window
    #   <%= cult_ui_mock_browser_window(variant: :chrome, header_style: :full, size: :lg, show_sidebar: true,
    #                                   url: "https://example.com/dashboard",
    #                                   sidebar_items: [{ label: "Overview", active: true, icon: :house },
    #                                                   { label: "Users", badge: "12", icon: :users }]) do %>
    #     <p class="p-6 text-sm text-muted-foreground">Your page here</p>
    #   <% end %>
    # @example A plain Safari window, its sidebar on the right
    #   <%= cult_ui_mock_browser_window(variant: :safari, show_sidebar: true, sidebar_position: :right) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_mock_browser_window

      CONTROLLER = :"community--cult-ui-mock-browser-window"
      VARIANTS = %i[generic chrome safari].freeze
      HEADER_STYLES = %i[minimal full].freeze
      SIZES = %i[sm md lg xl].freeze
      SIDEBAR_POSITIONS = %i[left right top bottom].freeze
      # The window lights, left to right.
      LIGHTS = %i[close minimize zoom].freeze
      # The original's address when none is given.
      URL = "https://example.com"
      # The original's sidebar when it is shown with no items.
      SIDEBAR_ITEMS = [
        { label: "Dashboard", active: true },
        { label: "Analytics", badge: "3" },
        { label: "Settings" },
        { label: "Profile" }
      ].freeze

      AGENT_RULES = [
        "The content block fills the window's main area, which has no padding of its own: give the content its own " \
        "padding. size: sets the height (sm 16rem to xl 32rem) and the widest width; add w-full where it sits in a " \
        "flex row.",
        "sidebar_items: are hashes of label:, active:, badge: and icon: (a Poetry icon name). The sidebar is drawn " \
        "when show_sidebar: is true or sidebar_items: are given, so a control can show it later.",
        "With an id:, a control with data-cult-ui-mock-browser-window-for: the id and " \
        "data-cult-ui-mock-browser-window-option: an option's name (variant, header_style, size, show_sidebar, " \
        "sidebar_position, url) changes it at once: a poetry_select, a poetry_switch or a text input. A button with " \
        "command: \"--configure\", commandfor: the id and a value such as \"variant=safari&size=md\" sets several."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            action :command, on: :command
          end
        end
        on :url do
          controller(CONTROLLER) { target :url }
        end
      end

      option :variant, :symbol, default: :generic,
                                doc: "The window's look: generic and safari draw ringed lights and a rounded address " \
                                     "bar, chrome bare lights and a pill."
      option :header_style, :symbol, default: :minimal,
                                     doc: "minimal draws the lights alone (grey rings, but in chrome); full lights " \
                                          "them and adds the address bar."
      option :size, :symbol, default: :md,
                             doc: "The window's height and widest width: sm (16rem, 24rem), md (20rem, 42rem), " \
                                  "lg (24rem, 56rem) or xl (32rem, 72rem); the sidebar is 8 to 16rem wide with it."
      option :show_sidebar, :boolean, default: false, doc: "Shows the sidebar."
      option :sidebar_position, :symbol, default: :left,
                                         doc: "Where the sidebar sits: left, right, or top or bottom as a 4rem bar " \
                                              "with the items in a row."
      option :url, :string, default: URL, doc: "The address bar's text."
      option :sidebar_items, ActiveModel::Type::Value.new,
             doc: "The sidebar's items, hashes of label:, active:, badge: and icon: (a Poetry icon name); without " \
                  "them the original's four (Dashboard, Analytics, Settings, Profile)."

      validates :variant, inclusion: { in: VARIANTS }
      validates :header_style, inclusion: { in: HEADER_STYLES }
      validates :size, inclusion: { in: SIZES }
      validates :sidebar_position, inclusion: { in: SIDEBAR_POSITIONS }

      part "cult-ui-mock-browser-window", "The window: its height and widest width come from size:, and it fades " \
                                          "out over its lower half",
           states: {
             "data-variant" => { condition: "always - the look", values: VARIANTS.map(&:to_s) },
             "data-header-style" => { condition: "always - the header", values: HEADER_STYLES.map(&:to_s) },
             "data-size" => { condition: "always - the size", values: SIZES.map(&:to_s) },
             "data-show-sidebar" => { condition: "always - whether the sidebar shows", values: %w[true false] },
             "data-sidebar-position" => { condition: "always - the sidebar's side", values: SIDEBAR_POSITIONS.map(&:to_s) }
           }
      part "cult-ui-mock-browser-window-header", "The bar across the top"
      part "cult-ui-mock-browser-window-lights", "The three window lights, decoration"
      part "cult-ui-mock-browser-window-close", "The left light, red when lit"
      part "cult-ui-mock-browser-window-minimize", "The middle light, yellow when lit"
      part "cult-ui-mock-browser-window-zoom", "The right light, green when lit"
      part "cult-ui-mock-browser-window-close-mark", "The dash a lit close light shows under the pointer"
      part "cult-ui-mock-browser-window-minimize-mark", "The dash a lit minimize light shows under the pointer"
      part "cult-ui-mock-browser-window-zoom-mark", "The square a lit zoom light shows under the pointer"
      part "cult-ui-mock-browser-window-address", "The address bar's place, hidden under a minimal header"
      part "cult-ui-mock-browser-window-address-bar", "The address bar: a lock and the address"
      part "cult-ui-mock-browser-window-lock", "The lock before the address"
      part "cult-ui-mock-browser-window-url", "The address, cut short with an ellipsis"
      part "cult-ui-mock-browser-window-body", "Everything under the header: the sidebar and the main area"
      part "cult-ui-mock-browser-window-sidebar", "The sidebar, on the side data-sidebar-position names"
      part "cult-ui-mock-browser-window-sidebar-list", "The sidebar's items, in a column (in a row at top or bottom)"
      part "cult-ui-mock-browser-window-sidebar-item", "One item", states: { "data-active" => { condition: "active: is true" } }
      part "cult-ui-mock-browser-window-sidebar-icon", "An item's icon"
      part "cult-ui-mock-browser-window-sidebar-label", "An item's label"
      part "cult-ui-mock-browser-window-sidebar-badge", "An item's badge"
      part "cult-ui-mock-browser-window-content", "The main area, holding the content block"

      private

      # The root's state, which the stylesheet and the controller read.
      def window_attributes
        root_attributes("data-variant" => variant.to_s, "data-header-style" => header_style.to_s,
                        "data-size" => size.to_s, "data-show-sidebar" => show_sidebar.to_s,
                        "data-sidebar-position" => sidebar_position.to_s)
      end

      def address = url.nil? ? URL : url

      def sidebar? = show_sidebar || sidebar_items.present?

      def items
        Array(sidebar_items.presence || SIDEBAR_ITEMS).map { |item| item.to_h.transform_keys(&:to_sym) }
      end

      def light_attributes(light)
        element_attributes(:light, { "data-slot" => "#{root_slot}-#{light}" })
      end

      def mark_attributes(light)
        element_attributes(light == :zoom ? :zoom_mark : :mark, { "data-slot" => "#{root_slot}-#{light}-mark" })
      end

      def item_attributes(item)
        active = item[:active].present?
        element_attributes(:sidebar_item, { "class" => "#{css(:sidebar_item)} #{css(active ? :active_item : :idle_item)}",
                                            "data-active" => (true if active),
                                            "aria-current" => ("page" if active) })
      end

      def badge?(item) = !item[:badge].nil? && item[:badge].to_s != ""
    end
  end
end
