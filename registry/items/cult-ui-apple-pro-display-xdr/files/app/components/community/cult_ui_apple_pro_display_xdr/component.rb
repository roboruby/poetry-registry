# frozen_string_literal: true

module Community
  module CultUiAppleProDisplayXdr
    # A studio display drawn as a picture: a brushed aluminium frame, the
    # black bezel with its camera and green light, a 16:9 screen, and the
    # stand with its cable opening and foot. The screen shows one of four
    # built-in screens (a colour grading app, the wallpaper, a photo editor,
    # a gradient) with a dock of app marks over it; a content block takes
    # the screen's place instead, with no dock.
    #
    # A click on the screen (Enter or Space on it) shows the next built-in
    # screen. The dock's marks swell toward the pointer on Poetry's dock and
    # name themselves in a tooltip; a click on one does not change the
    # screen. Hovering the display lights a glow in the screen's colour, and
    # hovering the camera blinks its light for 700 ms.
    #
    # Adapted from cult-ui's apple-pro-display-xdr (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The React
    # version wraps the display in a box the height of the window; here the
    # display is the root, and images are never bundled, so the wallpaper
    # is an address (wallpaper_src:) drawn over the wallpaper's colours.
    #
    # @example A display that opens on the colour grading screen
    #   <%= cult_ui_apple_pro_display_xdr(initial_mode: :grading, wallpaper_src: image_url("wallpaper.jpg")) %>
    # @example A display showing the page's own content
    #   <%= cult_ui_apple_pro_display_xdr do %>
    #     <div class="flex size-full items-center justify-center bg-black text-white">Hello</div>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_apple_pro_display_xdr

      CONTROLLER = :"community--cult-ui-apple-pro-display-xdr"
      # The built-in screens, in the order a click steps through them.
      MODES = %i[grading wallpaper photo gradient].freeze
      # The dock's marks, left to right; the key picks the mark and its tile.
      APPS = {
        "finder" => "Finder", "calendar" => "Google Calendar", "safari" => "Safari", "claude" => "Claude Code",
        "zoom" => "Zoom", "figma" => "Figma", "spotify" => "Spotify", "discord" => "Discord",
        "app-store" => "App Store"
      }.freeze

      AGENT_RULES = [
        "The display is a picture of hardware in its own colours; it is never wider than its container, " \
        "752px at most, and a width class sizes it.",
        "wallpaper_src: is the wallpaper screen's image address; without it the wallpaper screen shows " \
        "the wallpaper's colours as a gradient.",
        "A content block replaces the four built-in screens and the dock and fills the 16:9 screen; " \
        "give it its own background."
      ].freeze

      use_stimulus do
        on :root do
          controller CONTROLLER do
            register
            value :mode, from: :mode_name
          end
        end
        on :cycle do
          controller CONTROLLER do
            target :cycle
            action :cycle, on: :click
          end
        end
        on :camera do
          controller CONTROLLER do
            target :camera
            action :blink, on: :mouseenter
          end
        end
        on :pane do
          controller(CONTROLLER) { target :pane }
        end
      end

      option :initial_mode, :symbol, default: :wallpaper,
                                     doc: "The built-in screen shown first: grading, wallpaper, photo or gradient."
      option :wallpaper_src, :string, doc: "The wallpaper screen's image address; without it the screen shows " \
                                           "the wallpaper's colours."
      option :label, :string, default: "Apple Studio Display", doc: "The display's accessible name."

      validates :initial_mode, inclusion: { in: MODES }

      part "cult-ui-apple-pro-display-xdr", "The display and its stand, never wider than its container (752px at most)",
           states: { "data-mode" => { condition: "always - the built-in screen shown", values: MODES.map(&:to_s) } }
      part "cult-ui-apple-pro-display-xdr-figure", "The display; hovering it lights a glow in the screen's colour"
      part "cult-ui-apple-pro-display-xdr-frame", "The brushed aluminium frame"
      part "cult-ui-apple-pro-display-xdr-bezel", "The black bezel around the screen"
      part "cult-ui-apple-pro-display-xdr-camera", "The camera and its light; hovering it blinks the light",
           states: { "data-led" => "the light is on (700 ms after the pointer arrives)" }
      part "cult-ui-apple-pro-display-xdr-screen", "The 16:9 screen"
      part "cult-ui-apple-pro-display-xdr-view", "What the screen shows: the built-in screens or the content block"
      part "cult-ui-apple-pro-display-xdr-pane", "One built-in screen; the ones not shown are hidden",
           states: { "data-screen" => { condition: "always - which screen", values: MODES.map(&:to_s) } }
      part "cult-ui-apple-pro-display-xdr-cycle", "The button over the screen that shows the next screen"
      part "cult-ui-apple-pro-display-xdr-face", "A dock tile's face, in its app's colour",
           states: { "data-app" => { condition: "always - the app", values: APPS.keys + %w[downloads] } }
      part "cult-ui-apple-pro-display-xdr-stand", "The stand: the hinge, the column and the foot"
      part "cult-ui-apple-pro-display-xdr-neck", "The stand's column, holding the cable opening (a button named in a tooltip)"

      private

      def mode_name = initial_mode.to_s
      def apps = APPS
      def mode?(mode) = initial_mode == mode

      # The prefix of every id in the dock's marks, asked for once.
      def icon_prefix = @icon_prefix ||= poetry_instance_id("cult-ui-apple-pro-display-xdr")

      def mark(app) = Icons.svg(app, prefix: icon_prefix, css_class: css(:glyph))
      def download_mark = Icons.download(css_class: css(:download_glyph))

      # A built-in screen's pane, hidden unless it is the one shown.
      def pane_attributes(mode, extra = {})
        element_attributes(:pane, { "class" => css(mode), "data-screen" => mode.to_s, "hidden" => !mode?(mode) }.merge(extra))
      end

      # The dock: Poetry's dock with the original's reach (118px), its
      # largest swell (1.44) and its spring.
      def dock
        Poetry::Motion::Dock::Component.new(label: "Application dock (demo)", magnification: 1.44, distance: 118,
                                            spring: { stiffness: 380, damping: 26, mass: 0.12 }, class: css(:dock))
      end

      # A tooltip over one of the dock's tiles, above it, named for its app.
      def tile_tooltip = Poetry::Ui::Tooltip::Component.new(side: :top, delay_duration: 600, class: css(:tile),
                                                            content_class: css(:tip))

      def tile_attributes(name, wiring)
        Poetry::Core::HTML::Attributes.merged({ type: "button", "aria-label": name, class: css(:tile_button) }, wiring)
                                      .symbolize_keys
      end

      def cable_tooltip = Poetry::Ui::Tooltip::Component.new(side: :right, delay_duration: 600,
                                                             content_class: css(:cable_tip))

      def cable_attributes(wiring)
        own = { type: "button", "aria-label": "Cable management opening", class: css(:cable) }
        Poetry::Core::HTML::Attributes.merged(own, wiring).symbolize_keys
      end
    end
  end
end
