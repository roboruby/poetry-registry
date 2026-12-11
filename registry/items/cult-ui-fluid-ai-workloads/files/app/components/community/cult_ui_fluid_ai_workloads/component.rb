# frozen_string_literal: true

module Community
  module CultUiFluidAiWorkloads
    # An illustration of one request fanning out to four workloads: a chat
    # card on the left, a centre card with a triangle mark, and four branch
    # lines in four colours ending at four result cards. One SVG in a
    # 448 by 195 box that scales to the width and height it is given. The
    # card, bubble, mark and connector colours follow the theme; the four
    # branch colours are the illustration's own. Any CSS colour works in
    # every colour option, theme tokens included. Each instance takes its own
    # filter and clip ids, so several share a page.
    #
    # Adapted from cult-ui's fluid-ai-workloads (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The illustration at a fixed size
    #   <%= cult_ui_fluid_ai_workloads(width: 400, height: 200) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_fluid_ai_workloads

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "Every colour option takes any CSS colour, a theme token such as var(--card) included.",
        "label: names the illustration for assistive technology."
      ].freeze

      SHADOW_PATHS = [
        "M191 76.76C191 70.14 196.37 64.76 203 64.76H245C251.63 64.76 257 70.14 257 76.76V118.96C257 125.59 251.63 130.96 245 130.96H203C196.37 130.96 191 125.59 191 118.96V76.76Z",
        "M313 166.04C313 161.62 316.58 158.04 321 158.04H438C442.42 158.04 446 161.62 446 166.04V185C446 189.42 442.42 193 438 193H321C316.58 193 313 189.42 313 185V166.04Z",
        "M313 114.89C313 110.47 316.58 106.89 321 106.89H438C442.42 106.89 446 110.47 446 114.89V133.85C446 138.27 442.42 141.85 438 141.85H321C316.58 141.85 313 138.27 313 133.85V114.89Z",
        "M313 62.16C313 57.74 316.58 54.16 321 54.16H438C442.42 54.16 446 57.74 446 62.16V81.12C446 85.53 442.42 89.12 438 89.12H321C316.58 89.12 313 85.53 313 81.12V62.16Z",
        "M313 11.01C313 6.59 316.58 3.01 321 3.01H438C442.42 3.01 446 6.59 446 11.01V29.96C446 34.38 442.42 37.96 438 37.96H321C316.58 37.96 313 34.38 313 29.96V11.01Z"
      ].freeze

      DOTS = [ 15.06, 24.86, 34.65 ].freeze

      # x, y, width, height of the four chat bubbles.
      BUBBLES = [ [ 17, 61, 98, 16 ], [ 17, 87, 49, 16 ], [ 101, 113, 50, 17 ], [ 17, 140, 65, 41 ] ].freeze

      CENTER_CARD = "M245 62.35C251.85 62.35 257.41 67.9 257.41 74.76V116.96C257.41 123.81 251.85 129.36 245 129.36H203C196.15 129.36 190.59 123.81 190.59 116.96V74.76C190.59 67.9 196.15 62.35 203 62.35H245Z"

      # The branch lines, each with the option that colours it.
      BRANCHES = [
        [ :line_color_bottom, "M244 95.857L276 95.858C282.63 95.858 288 101.23 288 107.86V161.09C288 167.72 293.37 173.09 300 173.09C316.05 173.09 330.36 173.09 330.36 173.09" ],
        [ :line_color_top, "M244 95.858L276 95.857C282.63 95.857 288 90.48 288 83.86V30.63C288 24 293.37 18.63 300 18.63C316.05 18.63 330.36 18.63 330.36 18.63" ],
        [ :line_color_lower_mid, "M243.59 95.856L276 95.856C282.63 95.857 288 101.23 288 107.86V111.94C288 117.46 292.48 121.94 298 121.94C314.75 121.94 329.98 121.94 329.98 121.94" ],
        [ :line_color_upper_mid, "M243.59 95.858L276 95.858C282.63 95.858 288 90.49 288 83.86V79.78C288 74.26 292.48 69.78 298 69.78C314.75 69.78 329.98 69.78 329.98 69.78" ]
      ].freeze

      # Each right card's path and the centre of its connector dot, if any.
      RIGHT_CARDS = [
        [ "M438 0.5C442.69 0.5 446.5 4.31 446.5 9V27.96C446.5 32.65 442.69 36.46 438 36.46H321C316.31 36.46 312.5 32.65 312.5 27.96V9C312.5 4.31 316.31 0.5 321 0.5H438Z", nil ],
        [ "M438 51.65C442.69 51.65 446.5 55.46 446.5 60.15V79.11C446.5 83.8 442.69 87.61 438 87.61H321C316.31 87.61 312.5 83.8 312.5 79.11V60.15C312.5 55.46 316.31 51.65 321 51.65H438Z", [ 312.27, 69.65 ] ],
        [ "M438 104.38C442.69 104.38 446.5 108.19 446.5 112.88V131.84C446.5 136.54 442.69 140.34 438 140.34H321C316.31 140.34 312.5 136.54 312.5 131.84V112.88C312.5 108.19 316.31 104.38 321 104.38H438Z", [ 312.5, 121.88 ] ],
        [ "M438 155.54C442.69 155.54 446.5 159.34 446.5 164.04V182.99C446.5 187.69 442.69 191.49 438 191.49H321C316.31 191.49 312.5 187.69 312.5 182.99V164.04C312.5 159.34 316.31 155.54 321 155.54H438Z", [ 312.27, 173.04 ] ]
      ].freeze

      option :width, :integer, default: 448, doc: "The SVG's width in pixels."
      option :height, :integer, default: 195, doc: "The SVG's height in pixels."
      option :label, :string, default: "Fluid AI workloads illustration", doc: "The accessible name."
      option :background_color, :string, default: "var(--background)", doc: "The ground behind the drawing."
      option :card_fill, :string, default: "var(--card)", doc: "The fill of every card."
      option :card_stroke, :string, default: "var(--border)", doc: "The outline of every card."
      option :bubble_fill, :string, default: "var(--muted)", doc: "The fill of the chat bubbles."
      option :bubble_stroke, :string, default: "var(--border)", doc: "The outline of the chat bubbles."
      option :logo_color, :string, default: "var(--foreground)", doc: "The centre mark and the three window dots."
      option :connector_line_color, :string, default: "var(--muted-foreground)", doc: "The short line from the chat card to the centre card."
      option :connector_dot_fill, :string, default: "var(--card)", doc: "The fill of the dots where lines meet the right cards."
      option :connector_dot_stroke, :string, default: "var(--border)", doc: "The outline of those dots."
      option :line_color_top, :string, default: "#52AEFF", doc: "The top branch line."
      option :line_color_upper_mid, :string, default: "#E5484D", doc: "The upper middle branch line."
      option :line_color_lower_mid, :string, default: "#FFB224", doc: "The lower middle branch line."
      option :line_color_bottom, :string, default: "#45DEC4", doc: "The bottom branch line."

      part "cult-ui-fluid-ai-workloads", "The SVG root"

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-fluid-ai-workloads")

      def shadow_filter_id = "#{base_id}-shadow-filter"

      def left_clip_id = "#{base_id}-left-card-clip"

      def logo_clip_id = "#{base_id}-center-logo-clip"
    end
  end
end
