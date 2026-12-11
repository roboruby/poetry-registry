# frozen_string_literal: true

module Community
  module CultUiIllustrationFluidRendering
    # An illustration of rendering fluidly across a stack: a browser card
    # with placeholder content on the left, a connector to a centre card
    # with a triangle, and four coloured lines leaving it for four
    # destination cards, each with a logo and a name. One SVG in a 448 by
    # 195 box that scales to the width and height it is given. The cards,
    # placeholders and text follow the theme; the four lines keep their own
    # colours, and so do the default logos' brand colours. Any CSS colour
    # works in every colour option, theme tokens included. Each instance
    # takes its own filter and mask ids, so several share a page.
    #
    # Adapted from cult-ui's illustration-fluid-rendering (MIT, Copyright
    # (c) 2023 Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The illustration
    #   <%= cult_ui_illustration_fluid_rendering %>
    #
    # @example Other names
    #   <%= cult_ui_illustration_fluid_rendering(labels: ["Storefront", "Catalog", "CMS", "Checkout"]) %>
    #
    # @example An icon in the top card
    #   <%= cult_ui_illustration_fluid_rendering do |c| %>
    #     <% c.with_top_icon do %>
    #       <circle cx="8" cy="8" r="6" fill="currentColor"/>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_fluid_rendering

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "class: \"h-auto\" lets it shrink in proportion when its container is narrower than width:.",
        "Every colour option takes any CSS colour, a theme token such as var(--card) included.",
        "labels: are the four destination names, top to bottom.",
        "top_icon, upper_mid_icon, lower_mid_icon and bottom_icon slots take SVG markup drawn in the card's own " \
        "coordinates, from (318, 7), (321, 62), (321, 117) and (321, 167), replacing the default logo."
      ].freeze

      SHADOW_RECTS = [
        "M191 76.76C191 70.14 196.37 64.76 203 64.76H245C251.63 64.76 257 70.14 257 76.76V118.96C257 125.59 251.63 130.96 245 130.96H203C196.37 130.96 191 125.59 191 118.96V76.76Z",
        "M313 166.04C313 161.62 316.58 158.04 321 158.04H438C442.42 158.04 446 161.62 446 166.04V185C446 189.42 442.42 193 438 193H321C316.58 193 313 189.42 313 185V166.04Z",
        "M313 114.89C313 110.47 316.58 106.89 321 106.89H438C442.42 106.89 446 110.47 446 114.89V133.85C446 138.27 442.42 141.85 438 141.85H321C316.58 141.85 313 138.27 313 133.85V114.89Z",
        "M313 62.16C313 57.74 316.58 54.16 321 54.16H438C442.42 54.16 446 57.74 446 62.16V81.12C446 85.53 442.42 89.12 438 89.12H321C316.58 89.12 313 85.53 313 81.12V62.16Z",
        "M313 11.01C313 6.59 316.58 3.01 321 3.01H438C442.42 3.01 446 6.59 446 11.01V29.96C446 34.38 442.42 37.96 438 37.96H321C316.58 37.96 313 34.38 313 29.96V11.01Z"
      ].freeze

      BROWSER_DOTS = [ 15.06, 24.86, 34.65 ].freeze

      CENTRE_CARD = "M245 62.35C251.85 62.35 257.41 67.91 257.41 74.76V116.96C257.41 123.81 251.85 129.36 245 129.36H203C196.15 129.36 190.59 123.81 190.59 116.96V74.76C190.59 67.91 196.15 62.35 203 62.35H245Z"

      # The four lines, in the original's order: teal, blue, orange, red.
      LINES = [
        [ :line_color_teal, "M244 95.86L276 95.86C282.63 95.86 288 101.23 288 107.86V161.09C288 167.72 293.37 173.09 300 173.09C316.05 173.09 330.36 173.09 330.36 173.09" ],
        [ :line_color_blue, "M244 95.86L276 95.86C282.63 95.86 288 90.48 288 83.86V30.63C288 24 293.37 18.63 300 18.63C316.05 18.63 330.36 18.63 330.36 18.63" ],
        [ :line_color_orange, "M243.59 95.86L276 95.86C282.63 95.86 288 101.23 288 107.86V111.94C288 117.46 292.48 121.94 298 121.94C314.75 121.94 329.98 121.94 329.98 121.94" ],
        [ :line_color_red, "M243.59 95.86L276 95.86C282.63 95.86 288 90.49 288 83.86V79.78C288 74.26 292.48 69.78 298 69.78C314.75 69.78 329.98 69.78 329.98 69.78" ]
      ].freeze

      # The destination cards, bottom to top as the original draws them:
      # slot, card outline, icon origin, label index, label y, dot cx, dot cy.
      DESTINATIONS = [
        [ :bottom_icon, "M438 155.54C442.69 155.54 446.5 159.34 446.5 164.04V182.99C446.5 187.69 442.69 191.49 438 191.49H321C316.31 191.49 312.5 187.69 312.5 182.99V164.04C312.5 159.34 316.31 155.54 321 155.54H438Z", [ 321, 167 ], 3, 175, 312.27, 173.04 ],
        [ :lower_mid_icon, "M438 104.38C442.69 104.38 446.5 108.19 446.5 112.88V131.84C446.5 136.54 442.69 140.34 438 140.34H321C316.31 140.34 312.5 136.54 312.5 131.84V112.88C312.5 108.19 316.31 104.38 321 104.38H438Z", [ 321, 117 ], 2, 125, 312.5, 121.88 ],
        [ :upper_mid_icon, "M438 51.65C442.69 51.65 446.5 55.46 446.5 60.15V79.11C446.5 83.8 442.69 87.61 438 87.61H321C316.31 87.61 312.5 83.8 312.5 79.11V60.15C312.5 55.46 316.31 51.65 321 51.65H438Z", [ 321, 62 ], 1, 73, 312.5, 69.63 ],
        [ :top_icon, "M438 0.5C442.69 0.5 446.5 4.31 446.5 9V27.96C446.5 32.65 442.69 36.46 438 36.46H321C316.31 36.46 312.5 32.65 312.5 27.96V9C312.5 4.31 316.31 0.5 321 0.5H438Z", [ 318, 7 ], 0, 22, 312.5, 18.48 ]
      ].freeze

      MOUNTAINS = "M31.43 121.54L29.31 119.7C28.12 118.68 26.34 118.77 25.26 119.91L12.79 133.15C11.03 135.02 12.36 138.08 14.93 138.08H74.7C77.25 138.08 78.58 135.05 76.85 133.17L52.54 106.79C51.36 105.51 49.33 105.53 48.18 106.84L35.55 121.25C34.49 122.46 32.65 122.59 31.43 121.54Z"

      SHOPIFY_PATH = "M333.16 8.56C333.04 8.48 332.88 8.48 332.76 8.52L331.08 9.08C330.92 8.56 330.68 8.08 330.28 7.68C329.72 7.12 329 6.88 328.2 6.88C328.08 6.88 327.96 6.88 327.84 6.92C327.76 6.8 327.64 6.72 327.52 6.64C327.08 6.32 326.52 6.16 325.88 6.16C324.68 6.16 323.48 6.92 322.52 8.24C321.84 9.2 321.32 10.4 321.16 11.32L318.96 11.96C318.28 12.16 318.24 12.2 318.16 12.84C318.12 13.32 316.68 24.2 316.68 24.2L328.96 26.36L335.32 24.84C335.32 24.84 333.24 8.68 333.16 8.56ZM330.04 9.4L328.08 10L328.08 9.6C328.08 8.8 327.96 8.16 327.76 7.68C328.48 7.8 328.92 8.6 330.04 9.4ZM326.84 7.92C327.08 8.4 327.24 9.08 327.24 10L325.08 10.68C325.36 9.52 326 8.56 326.84 7.92ZM325.76 7.04C325.92 7.04 326.04 7.08 326.16 7.12C325.08 7.92 324.28 9.2 324 10.96L322.2 11.52C322.56 10 323.96 7.04 325.76 7.04Z"
      BIG_COMMERCE_PATH = "M334.84 62.61C334.91 62.54 335.02 62.59 335 62.69V76.49C335 76.54 334.95 76.58 334.9 76.58H321.12C321.01 76.58 320.96 76.45 321.04 76.37L326.77 70.66V74.6C326.77 74.65 326.82 74.7 326.88 74.7H330.58C331.92 74.7 332.62 73.87 332.62 72.84C332.62 72.1 332.19 71.47 331.59 71.24C331.5 71.2 331.5 71.09 331.58 71.05C332.1 70.82 332.59 70.29 332.59 69.57C332.59 68.66 331.8 67.82 330.47 67.82H329.62L334.84 62.61ZM330.2 71.83C330.78 71.83 331.1 72.18 331.1 72.62C331.1 73.12 330.76 73.41 330.2 73.41H328.38C328.32 73.41 328.28 73.36 328.27 73.3V71.93C328.27 71.88 328.32 71.83 328.38 71.83H330.2ZM330.14 69.11C330.64 69.11 330.96 69.41 330.96 69.83C330.96 70.27 330.64 70.55 330.14 70.55H328.38C328.32 70.55 328.28 70.51 328.27 70.45V69.21C328.27 69.16 328.32 69.11 328.38 69.11H330.14Z"
      CONTENTFUL_PATH = "M326.83 118.41C327.28 117.93 327.91 117.63 328.6 117.63C329.53 117.63 330.33 118.16 330.76 118.94C331.15 118.76 331.56 118.67 331.98 118.67C333.65 118.67 335 120.06 335 121.77C335 123.49 333.65 124.87 331.98 124.87C331.78 124.87 331.58 124.85 331.38 124.81C331.01 125.5 330.28 125.96 329.46 125.96C329.12 125.96 328.79 125.89 328.49 125.74C328.11 126.65 327.22 127.3 326.18 127.3C325.09 127.3 324.17 126.6 323.82 125.62C323.66 125.66 323.5 125.67 323.34 125.67C322.04 125.67 321 124.6 321 123.27C321 122.38 321.47 121.61 322.17 121.19C322.02 120.84 321.94 120.47 321.94 120.09C321.94 118.56 323.16 117.32 324.67 117.32C325.55 117.32 326.33 117.75 326.83 118.41"
      STORE_PATH = "M331.35 167.34C332 167.34 332.62 167.63 333.03 168.13L334.06 169.36C334.38 169.75 334.56 170.24 334.56 170.76V179.59H321.44V170.76C321.44 170.31 321.58 169.87 321.83 169.51L321.94 169.36L322.97 168.13C323.38 167.63 324 167.34 324.65 167.34H331.35ZM329.97 172.57C329.49 173.12 328.79 173.46 328 173.46C327.22 173.46 326.51 173.12 326.03 172.57C325.55 173.12 324.85 173.46 324.06 173.46C323.58 173.46 323.14 173.33 322.75 173.11V178.28H326.25V176.96C326.25 176 327.03 175.21 328 175.21C328.97 175.21 329.75 176 329.75 176.96V178.28H333.25V173.11C332.86 173.33 332.42 173.46 331.94 173.46C331.15 173.46 330.45 173.12 329.97 172.57ZM328 176.53C327.76 176.53 327.56 176.72 327.56 176.96V178.28H328.44V176.96C328.44 176.72 328.24 176.53 328 176.53ZM324.65 168.65C324.39 168.65 324.14 168.77 323.98 168.97L322.95 170.2C322.82 170.35 322.75 170.55 322.75 170.76V170.84C322.75 171.56 323.34 172.15 324.06 172.15C324.79 172.15 325.38 171.56 325.38 170.84H326.69C326.69 171.56 327.28 172.15 328 172.15C328.73 172.15 329.31 171.56 329.31 170.84H330.63C330.63 171.56 331.21 172.15 331.94 172.15C332.66 172.15 333.25 171.56 333.25 170.84V170.76C333.25 170.55 333.18 170.35 333.05 170.2L332.02 168.97C331.86 168.77 331.61 168.65 331.35 168.65H324.65Z"

      option :width, :integer, default: 448, doc: "The SVG's width in pixels."
      option :height, :integer, default: 195, doc: "The SVG's height in pixels."
      option :label, :string, default: "Fluid rendering flow illustration", doc: "The accessible name."
      option :card_fill, :string, default: "var(--card)", doc: "The fill of the browser and destination cards, and of the picture's shapes."
      option :card_stroke, :string, default: "var(--border)", doc: "The outline of the cards."
      option :browser_dot_color, :string, default: "color-mix(in oklab, var(--foreground) 12%, transparent)", doc: "The three dots on the browser card."
      option :placeholder_fill, :string, default: "var(--card)", doc: "The fill of the browser's placeholder bars."
      option :placeholder_stroke, :string, default: "var(--border)", doc: "The outline of the placeholder shapes."
      option :dashed_stroke, :string, default: "color-mix(in oklab, var(--muted-foreground) 35%, transparent)", doc: "The dashed outlines in the browser."
      option :image_placeholder_fill, :string, default: "var(--muted)", doc: "The fill of the picture placeholders."
      option :line_color_teal, :string, default: "#45DEC4", doc: "The line to the bottom card."
      option :line_color_blue, :string, default: "#52AEFF", doc: "The line to the top card."
      option :line_color_orange, :string, default: "#FFB224", doc: "The line to the third card."
      option :line_color_red, :string, default: "#E5484D", doc: "The line to the second card."
      option :connector_fill, :string, default: "var(--card)", doc: "The fill of the dots where the lines meet the cards."
      option :connector_stroke, :string, default: "var(--border)", doc: "The outline of those dots."
      option :connector_line_color, :string, default: "color-mix(in oklab, var(--muted-foreground) 60%, transparent)", doc: "The line from the browser to the centre card."
      option :logo_color, :string, default: "var(--card-foreground)", doc: "The centre triangle and the BigCommerce logo."
      option :text_color, :string, default: "var(--foreground)", doc: "Colour the four icon slots draw in (currentColor)."
      option :muted_text_color, :string, default: "var(--muted-foreground)", doc: "The destination names and the store logo."
      option :labels, ActiveModel::Type::Value.new, default: [ "Shopify", "BigCommerce", "Contentful", "Vercel Store" ].freeze,
                                                    doc: "The four destination names, top to bottom."

      renders_one :top_icon, doc: "SVG markup replacing the Shopify logo, drawn from (318, 7)."
      renders_one :upper_mid_icon, doc: "SVG markup replacing the BigCommerce logo, drawn from (321, 62)."
      renders_one :lower_mid_icon, doc: "SVG markup replacing the Contentful logo, drawn from (321, 117)."
      renders_one :bottom_icon, doc: "SVG markup replacing the store logo, drawn from (321, 167)."

      part "cult-ui-illustration-fluid-rendering", "The SVG root"

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-illustration-fluid-rendering")

      def shadow_filter_id = "#{base_id}-fluid-rendering-shadow"

      def image_mask_id = "#{base_id}-img-mask"

      def label_for(index) = Array(labels)[index]

# The default logo of a destination card: path and fill.
def default_logo(slot_name)
  {
    top_icon: [ SHOPIFY_PATH, "#95BF47" ],
    upper_mid_icon: [ BIG_COMMERCE_PATH, logo_color ],
    lower_mid_icon: [ CONTENTFUL_PATH, "#00A1E0" ],
    bottom_icon: [ STORE_PATH, muted_text_color ]
  }.fetch(slot_name)
end

# The Contentful logo is the one filled with the even-odd rule.
def logo_rule(slot_name) = slot_name == :lower_mid_icon ? { "fill-rule" => "evenodd", "clip-rule" => "evenodd" } : {}
    end
  end
end
