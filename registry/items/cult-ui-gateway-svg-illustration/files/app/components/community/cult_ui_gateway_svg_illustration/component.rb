# frozen_string_literal: true

module Community
  module CultUiGatewaySvgIllustration
    # An overhead view of a gateway: a faint grid of rounded squares, three
    # node boxes along the top each with a glyph, three coloured lines
    # running down to a circle at the bottom that holds a triangle mark. One
    # SVG in a 264 by 120 box that scales to the width and height it is
    # given. The left and right glyphs are a gear and the centre one a
    # gauge; each is replaced by SVG markup passed to its slot. The grid,
    # box, circle and mark colours follow the theme; the three line colours
    # are the illustration's own. Each instance takes its own gradient and
    # clip ids, so several share a page.
    #
    # Adapted from cult-ui's gateway-svg-illustration (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The illustration
    #   <%= cult_ui_gateway_svg_illustration %>
    #
    # @example A different mark in the left box, no grid
    #   <%= cult_ui_gateway_svg_illustration(show_background_grid: false) do |c| %>
    #     <% c.with_left_icon do %>
    #       <path d="M6 4h14v14H6z" fill="currentColor"/>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_gateway_svg_illustration

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "Every colour option takes any CSS colour, a theme token such as var(--border) included.",
        "The three icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the node box."
      ].freeze

      GEAR_PATH = "M12.22 2h-.44a2 2 0 0 0-2 2v.18a2 2 0 0 1-1 1.73l-.43.25a2 2 0 0 1-2 0l-.15-.08a2 2 0 0 0-2.73.73l-.22.38a2 2 0 0 0 .73 2.73l.15.1a2 2 0 0 1 1 1.72v.51a2 2 0 0 1-1 1.74l-.15.09a2 2 0 0 0-.73 2.73l.22.38a2 2 0 0 0 2.73.73l.15-.08a2 2 0 0 1 2 0l.43.25a2 2 0 0 1 1 1.73V20a2 2 0 0 0 2 2h.44a2 2 0 0 0 2-2v-.18a2 2 0 0 1 1-1.73l.43-.25a2 2 0 0 1 2 0l.15.08a2 2 0 0 0 2.73-.73l.22-.39a2 2 0 0 0-.73-2.73l-.15-.08a2 2 0 0 1-1-1.74v-.5a2 2 0 0 1 1-1.74l.15-.09a2 2 0 0 0 .73-2.73l-.22-.38a2 2 0 0 0-2.73-.73l-.15.08a2 2 0 0 1-2 0l-.43-.25a2 2 0 0 1-1-1.73V4a2 2 0 0 0-2-2z"

      GAUGE_PATH = "M127.051 27.0498C128.859 25.242 131.41 24.6311 133.721 25.2149L132.866 26.3789C131.137 26.114 129.31 26.647 127.978 27.9785C125.757 30.1996 125.757 33.8004 127.978 36.0215L128.442 36.4854L127.515 37.4141L127.051 36.9502C124.317 34.2165 124.317 29.7835 127.051 27.0498ZM137.953 28.3194C139.625 31.0188 139.293 34.6077 136.95 36.9502L136.485 37.4141L135.558 36.4854L136.021 36.0215C137.791 34.2523 138.149 31.6089 137.1 29.4834L137.953 28.3194ZM135.725 26.0742C136.097 26.3086 136.445 26.5769 136.766 26.875L133.731 30.667C134.016 31.0363 134.187 31.4976 134.187 32C134.187 33.2081 133.208 34.1875 132 34.1875C130.792 34.1875 129.812 33.2081 129.812 32C129.812 30.7919 130.792 29.8125 132 29.8125C132.228 29.8125 132.447 29.8476 132.653 29.9121L135.725 26.0742ZM132 31.125C131.517 31.125 131.125 31.5168 131.125 32C131.125 32.4833 131.517 32.875 132 32.875C132.483 32.875 132.875 32.4833 132.875 32C132.875 31.5168 132.483 31.125 132 31.125Z"

      option :width, :integer, default: 264, doc: "The SVG's width in pixels."
      option :height, :integer, default: 120, doc: "The SVG's height in pixels."
      option :label, :string, default: "Gateway svg illustration", doc: "The accessible name."
      option :background_color, :string, default: "transparent", doc: "The ground behind the drawing; the bottom line fades into it."
      option :border_color, :string, default: "var(--border)", doc: "The grid squares, which fade outward."
      option :left_line_color, :string, default: "#0067D6", doc: "The line from the left box."
      option :center_line_color, :string, default: "#FFB224", doc: "The line from the centre box."
      option :right_line_color, :string, default: "#CA2A30", doc: "The line from the right box."
      option :logo_color, :string, default: "var(--foreground)", doc: "The triangle in the bottom circle."
      option :icon_color, :string, default: "var(--foreground)", doc: "The default glyphs in the three boxes."
      option :icon_box_fill, :string, default: "var(--card)", doc: "The fill of the three boxes."
      option :icon_box_stroke, :string, default: "var(--border)", doc: "The outline of the three boxes."
      option :circle_stroke_color, :string, default: "var(--muted-foreground)", doc: "The outline of the bottom circle and the top of the line below it."
      option :show_background_grid, :boolean, default: true, doc: "Whether the grid of rounded squares is drawn."

      renders_one :left_icon, doc: "SVG markup replacing the gear, drawn in a 32 by 32 box."
      renders_one :center_icon, doc: "SVG markup replacing the gauge, drawn in a 32 by 32 box."
      renders_one :right_icon, doc: "SVG markup replacing the gear, drawn in a 32 by 32 box."

      part "cult-ui-gateway-svg-illustration", "The SVG root"

      # Each node box: its slot and the corner (x, y) of its square, which
      # is also the origin of its glyph's box.
      BOXES = [
        [ :left_icon, 32, 16 ],
        [ :center_icon, 116, 16 ],
        [ :right_icon, 200, 16 ]
      ].freeze

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-gateway-svg-illustration")

      def clip_id = "#{base_id}-clip"

      def logo_clip_id = "#{base_id}-logo-clip"

      def left_id = "#{base_id}-left"

      def right_id = "#{base_id}-right"

      def bottom_id = "#{base_id}-bottom"

      def top_id(index) = "#{base_id}-top-#{index}"
    end
  end
end
