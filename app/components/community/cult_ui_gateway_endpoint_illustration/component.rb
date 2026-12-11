# frozen_string_literal: true

module Community
  module CultUiGatewayEndpointIllustration
    # An illustration of one gateway endpoint: a triangle mark in a circle,
    # three rings fading outward, a line coming in from the left and four
    # coloured lines leaving to four round icon bubbles. One SVG in a 264 by
    # 120 box that scales to the width and height it is given. The four
    # bubbles show an OpenAI, an Anthropic, an xAI and a "more" glyph; each
    # is replaced by SVG markup passed to its slot. The ring, bubble and mark
    # colours follow the theme; the four line colours are the illustration's
    # own. Each instance takes its own gradient and clip ids, so several
    # share a page.
    #
    # Adapted from cult-ui's gateway-endpoint-illustration (MIT, Copyright
    # (c) 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The illustration
    #   <%= cult_ui_gateway_endpoint_illustration %>
    #
    # @example A different mark in the top left bubble
    #   <%= cult_ui_gateway_endpoint_illustration do |c| %>
    #     <% c.with_top_left_icon do %>
    #       <path d="M6 4h14v14H6z" fill="currentColor"/>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_gateway_endpoint_illustration

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "Every colour option takes any CSS colour, a theme token such as var(--border) included.",
        "The four icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the bubble."
      ].freeze

      OPENAI_PATH = "M22.077 8.7301C22.399 7.7768 22.288 6.7325 21.773 5.8653C20.999 4.5353 19.443 3.851 17.923 4.173C17.247 3.4214 16.275 2.9939 15.257 3.0001C13.703 2.9966 12.325 3.9836 11.847 5.4422C10.848 5.6439 9.987 6.2604 9.483 7.1341C8.703 8.4606 8.881 10.1328 9.923 11.2703C9.601 12.2236 9.712 13.268 10.226 14.1351C11.001 15.4651 12.557 16.1494 14.077 15.8274C14.753 16.579 15.724 17.0065 16.743 16.9999C18.297 17.0039 19.676 16.016 20.154 14.556C21.152 14.3543 22.014 13.7379 22.518 12.8642C23.297 11.5376 23.119 9.8668 22.077 8.7292L22.077 8.7301ZM16.744 16.0851C16.122 16.086 15.519 15.8712 15.042 15.4778C15.063 15.4665 15.101 15.4459 15.125 15.431L17.951 13.821C18.095 13.74 18.184 13.5882 18.183 13.4242V9.494L19.377 10.1743C19.39 10.1805 19.398 10.1927 19.4 10.2067V13.4614C19.398 14.9086 18.21 16.082 16.744 16.0851ZM11.031 13.6775C10.719 13.1463 10.607 12.5238 10.714 11.9196C10.735 11.9318 10.772 11.9541 10.798 11.969L13.623 13.579C13.766 13.6617 13.944 13.6617 14.087 13.579L17.537 11.6137V12.9744C17.537 12.9884 17.531 13.002 17.52 13.0107L14.664 14.6378C13.392 15.3606 11.767 14.9309 11.032 13.6775H11.031ZM10.288 7.5922C10.598 7.0602 11.088 6.6533 11.671 6.442C11.671 6.466 11.67 6.5085 11.67 6.5382V9.7587C11.669 9.9223 11.758 10.0742 11.902 10.1551L15.351 12.1199L14.157 12.8003C14.145 12.8081 14.13 12.8095 14.117 12.8038L11.26 11.1754C9.991 10.45 9.556 8.8474 10.287 7.5926L10.288 7.5922ZM20.098 9.8449L16.649 7.8796L17.843 7.1997C17.855 7.1918 17.87 7.1905 17.883 7.1962L20.74 8.8233C22.011 9.5483 22.447 11.1535 21.712 12.4083C21.402 12.9394 20.912 13.3463 20.329 13.558V10.2413C20.33 10.0777 20.242 9.9263 20.098 9.8449H20.098ZM21.286 8.08C21.265 8.0673 21.229 8.0454 21.202 8.0305L18.377 6.4205C18.234 6.3378 18.057 6.3378 17.913 6.4205L14.464 8.3858V7.0252C14.463 7.0112 14.47 6.9976 14.48 6.9889L17.337 5.3618C18.608 4.6372 20.233 5.0669 20.968 6.3217C21.279 6.8528 21.391 7.4753 21.286 8.08ZM13.817 10.506L12.623 9.8252C12.61 9.8177 12.602 9.8046 12.6 9.7902V6.5382C12.601 5.0884 13.793 3.9132 15.261 3.9145C15.882 3.9145 16.485 4.1293 16.962 4.5227C16.941 4.534 16.904 4.5541 16.879 4.569L14.054 6.179C13.91 6.26 13.821 6.4118 13.822 6.5758L13.817 10.506ZM14.463 9.1328L16 8.25L17.537 9.1323V10.8968L16 11.7791L14.463 10.8968V9.1328Z"

      option :width, :integer, default: 264, doc: "The SVG's width in pixels."
      option :height, :integer, default: 120, doc: "The SVG's height in pixels."
      option :label, :string, default: "Gateway endpoint illustration", doc: "The accessible name."
      option :background_color, :string, default: "transparent", doc: "The ground behind the drawing; the rings and input line fade into it."
      option :circle_stroke_color, :string, default: "var(--border)", doc: "The three outer rings."
      option :center_circle_stroke, :string, default: "var(--muted-foreground)", doc: "The ring round the centre mark."
      option :logo_color, :string, default: "var(--foreground)", doc: "The centre triangle."
      option :icon_color, :string, default: "var(--foreground)", doc: "The default glyphs in the four bubbles."
      option :input_line_color, :string, default: "var(--muted-foreground)", doc: "The line coming in from the left."
      option :top_left_line_color, :string, default: "#0067D6", doc: "The line to the top left bubble."
      option :bottom_left_line_color, :string, default: "#067A6F", doc: "The line to the bottom left bubble."
      option :top_right_line_color, :string, default: "#CA2A30", doc: "The line to the top right bubble."
      option :bottom_right_line_color, :string, default: "#FFB224", doc: "The line to the bottom right bubble."
      option :icon_box_fill, :string, default: "var(--card)", doc: "The fill of the four bubbles."
      option :icon_box_stroke, :string, default: "var(--border)", doc: "The outline of the four bubbles."
      option :show_radial_circles, :boolean, default: true, doc: "Whether the three outer rings are drawn."

      renders_one :top_left_icon, doc: "SVG markup replacing the OpenAI glyph, drawn in a 32 by 32 box."
      renders_one :top_right_icon, doc: "SVG markup replacing the Anthropic glyph, drawn in a 32 by 32 box."
      renders_one :bottom_left_icon, doc: "SVG markup replacing the three dots, drawn in a 32 by 32 box."
      renders_one :bottom_right_icon, doc: "SVG markup replacing the xAI glyph, drawn in a 32 by 32 box."

      part "cult-ui-gateway-endpoint-illustration", "The SVG root"

      # Each bubble: its slot, the corner (x, y) of its circle and the
      # origin of its glyph's box.
      BUBBLES = [
        [ :top_left_icon, 180, 4, 180, 10 ],
        [ :top_right_icon, 226, 20, 226, 26 ],
        [ :bottom_right_icon, 226, 68, 226, 76 ],
        [ :bottom_left_icon, 180, 84, 186, 86 ]
      ].freeze

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-gateway-endpoint-illustration")

      def clip_id = "#{base_id}-clip"

      def ring_id(number) = "#{base_id}-circle#{number}"

      def input_line_id = "#{base_id}-input-line"
    end
  end
end
