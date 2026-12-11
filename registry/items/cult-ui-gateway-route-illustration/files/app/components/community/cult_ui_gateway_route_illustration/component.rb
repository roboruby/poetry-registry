# frozen_string_literal: true

module Community
  module CultUiGatewayRouteIllustration
    # An illustration of a gateway routing between models: a triangle mark
    # in a circle, a ring of three coloured arcs round it, a soft gradient
    # ring beneath the arcs and three round icon bubbles (top, left and
    # right) showing a Gemini, an Anthropic and a Cohere glyph. Each glyph
    # is replaced by SVG markup passed to its slot. One SVG in a 264 by 120
    # box that scales to the width and height it is given. The ring, bubble
    # and mark colours follow the theme; the three arc colours are the
    # illustration's own. Each instance takes its own clip ids, so several
    # share a page.
    #
    # Adapted from cult-ui's gateway-route-illustration (MIT, Copyright (c)
    # 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # gradient ring's two tints are mixed from its one colour in CSS, so any
    # CSS colour works.
    #
    # @example The illustration
    #   <%= cult_ui_gateway_route_illustration %>
    #
    # @example A different mark in the top bubble, no gradient ring
    #   <%= cult_ui_gateway_route_illustration(show_gradient_ring: false) do |c| %>
    #     <% c.with_top_icon do %>
    #       <path d="M6 4h14v14H6z" fill="currentColor"/>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_gateway_route_illustration

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "Every colour option takes any CSS colour, a theme token such as var(--border) included.",
        "The three icon slots take SVG markup drawn in a 32 by 32 box; it is placed inside the bubble."
      ].freeze

      option :width, :integer, default: 264, doc: "The SVG's width in pixels."
      option :height, :integer, default: 120, doc: "The SVG's height in pixels."
      option :label, :string, default: "Gateway route illustration", doc: "The accessible name."
      option :background_color, :string, default: "transparent", doc: "The ground behind the drawing."
      option :icon_box_fill, :string, default: "var(--card)", doc: "The fill of the three bubbles."
      option :icon_box_stroke, :string, default: "var(--border)", doc: "The outline of the three bubbles."
      option :logo_color, :string, default: "var(--foreground)", doc: "The centre triangle."
      option :inner_circle_color, :string, default: "var(--muted-foreground)", doc: "The ring round the centre mark."
      option :top_arc_color, :string, default: "#0067D6", doc: "The arc on the top right."
      option :bottom_arc_color, :string, default: "#CA2A30", doc: "The arc along the bottom."
      option :left_arc_color, :string, default: "#FFB224", doc: "The arc on the top left."
      option :icon_color, :string, default: "var(--foreground)", doc: "The default glyphs in the three bubbles."
      option :show_gradient_ring, :boolean, default: true, doc: "Whether the soft gradient ring under the arcs is drawn."
      option :gradient_color, :string, default: "var(--foreground)", doc: "The gradient ring's colour; its ends fade to a fraction of it."

      renders_one :top_icon, doc: "SVG markup replacing the Gemini glyph, drawn in a 32 by 32 box."
      renders_one :left_icon, doc: "SVG markup replacing the Anthropic glyph, drawn in a 32 by 32 box."
      renders_one :right_icon, doc: "SVG markup replacing the Cohere glyph, drawn in a 32 by 32 box."

      part "cult-ui-gateway-route-illustration", "The SVG root"

      # Each bubble: its slot and the corner (x, y) of its circle, which is
      # also the origin of its glyph's box.
      BUBBLES = [
        [ :right_icon, 155, 74 ],
        [ :left_icon, 76, 73 ],
        [ :top_icon, 116, 4 ]
      ].freeze

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-gateway-route-illustration")

      def clip_id = "#{base_id}-clip"

      def ring_clip_id = "#{base_id}-ring-clip"

      def root_style = "--cult-ui-gateway-route-illustration-gradient: #{gradient_color}"
    end
  end
end
