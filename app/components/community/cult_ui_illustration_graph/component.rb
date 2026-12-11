# frozen_string_literal: true

module Community
  module CultUiIllustrationGraph
    # An illustration of an API's error rate: a chart card with a badge, a
    # header, three grid lines and their labels, a line drawn through the
    # data points, and a footer card under it. The stretch of the line that
    # falls inside the error region is drawn again in red over a faint band
    # with dotted edges. One SVG in a 450 by 185 box that scales to the
    # width and height it is given. The cards, grid and text follow the
    # theme; the line's blue is the illustration's own. Any CSS colour works
    # in every colour option, theme tokens included. Each instance takes its
    # own filter ids, so several share a page.
    #
    # Adapted from cult-ui's illustration-graph (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example The illustration
    #   <%= cult_ui_illustration_graph %>
    #
    # @example Other data and words
    #   <%= cult_ui_illustration_graph(
    #         header_text: "checkout / p95 latency",
    #         y_axis_labels: ["2s", "1s", "0s"],
    #         x_axis_labels: ["24h ago", "now"],
    #         data_points: [{ x: 40, y: 100 }, { x: 230, y: 60 }, { x: 417.5, y: 104 }],
    #         error_region: { start: 180, end: 300 }
    #       ) %>
    #
    # @example An icon in the badge
    #   <%= cult_ui_illustration_graph(badge_text: "") do |c| %>
    #     <% c.with_badge_icon do %>
    #       <circle cx="12" cy="6" r="4" fill="currentColor"/>
    #     <% end %>
    #   <% end %>
    class Component < Poetry::Core::Component
      helper :cult_ui_illustration_graph

      AGENT_RULES = [
        "width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.",
        "class: \"h-auto\" lets it shrink in proportion when its container is narrower than width:.",
        "Every colour option takes any CSS colour, a theme token such as var(--card) included.",
        "data_points: are { x:, y: } in the 450 by 185 drawing: the chart's grid runs from x 39 to 419, " \
        "y 107 is its 0% line and y 51 its top line.",
        "Every word the illustration draws is an option: badge_text, header_text, footer_text, " \
        "y_axis_labels (three, top to bottom) and x_axis_labels (its start and end)."
      ].freeze

      DEFAULT_DATA_POINTS = [
        { x: 40, y: 107 },
        { x: 102, y: 107 },
        { x: 119.5, y: 105.5 },
        { x: 147.5, y: 107 },
        { x: 174.5, y: 107 },
        { x: 216.5, y: 107 },
        { x: 224, y: 99.5 },
        { x: 228.5, y: 102.5 },
        { x: 237, y: 90 },
        { x: 257, y: 84 },
        { x: 280.5, y: 50.5 },
        { x: 293.5, y: 55 },
        { x: 313.5, y: 53.5 },
        { x: 336.5, y: 74 },
        { x: 352.5, y: 99.5 },
        { x: 367, y: 107 },
        { x: 417.5, y: 107 }
      ].map(&:freeze).freeze

      # The baselines of the three y axis labels, top to bottom.
      Y_LABEL_BASELINES = [ 54, 82, 110 ].freeze

      # The centres of the two x axis labels, start and end.
      X_LABEL_CENTRES = [ 63, 400 ].freeze

      GRID_LINES = [ "M38.906 107.045H418.906", "M38.906 79.045H418.906", "M38.906 50.784H418.906" ].freeze

      # The footer's mark: cx, cy and how strongly the muted colour shows.
      FOOTER_DOTS = [
        [ 20.5, 158.66, 45 ], [ 22.07, 161.28, 65 ], [ 18.93, 161.28, 65 ],
        [ 20.5, 163.9, 100 ], [ 17.36, 163.9, 100 ], [ 23.64, 163.9, 100 ],
        [ 22.07, 166.52, 65 ], [ 25.22, 166.52, 45 ], [ 18.93, 166.52, 65 ], [ 15.79, 166.52, 45 ]
      ].freeze

      CHART_FILL = "M3 14C3 7.37258 8.37258 2 15 2H435C441.627 2 447 7.37258 447 14V125.178C447 131.806 441.627 137.178 435 137.178H15C8.37258 137.178 3 131.806 3 125.178V14Z"
      CHART_OUTLINE = "M435 1.5C441.904 1.5 447.5 7.09644 447.5 14V125.179C447.5 132.082 441.903 137.679 435 137.679H15C8.09652 137.679 2.50013 132.082 2.5 125.179V14L2.50391 13.6777C2.67484 6.92311 8.20418 1.5 15 1.5H435Z"
      FOOTER_FILL = "M3 156.589C3 149.962 8.37258 144.589 15 144.589H435C441.627 144.589 447 149.962 447 156.589V168.589C447 175.217 441.627 180.589 435 180.589H15C8.37258 180.589 3 175.217 3 168.589V156.589Z"
      FOOTER_OUTLINE = "M435 144.089C441.904 144.089 447.5 149.686 447.5 156.589V168.589C447.5 175.493 441.904 181.089 435 181.089H15C8.09644 181.089 2.5 175.493 2.5 168.589V156.589C2.5 149.686 8.09644 144.089 15 144.089H435Z"
      BADGE_OUTLINE = "M21 14.5H41C44.0376 14.5 46.5 16.9624 46.5 20V28C46.5 31.0376 44.0376 33.5 41 33.5H21C17.9624 33.5 15.5 31.0376 15.5 28V20C15.5 16.9624 17.9624 14.5 21 14.5Z"

      option :width, :integer, default: 450, doc: "The SVG's width in pixels."
      option :height, :integer, default: 185, doc: "The SVG's height in pixels."
      option :label, :string, default: "API error rate graph", doc: "The accessible name."
      option :background_color, :string, default: "transparent", doc: "The ground behind the drawing."
      option :card_fill, :string, default: "var(--card)", doc: "The fill of the chart and footer cards."
      option :card_stroke, :string, default: "var(--border)", doc: "The outline of both cards."
      option :grid_line_color, :string, default: "var(--border)", doc: "The three grid lines."
      option :primary_line_color, :string, default: "#0070F3", doc: "The data line outside the error region."
      option :error_line_color, :string, default: "var(--destructive)", doc: "The data line inside the error region."
      option :error_badge_color, :string, default: "var(--destructive)", doc: "The badge's outline."
      option :error_badge_text_color, :string, default: "var(--destructive)", doc: "The badge's text."
      option :highlight_area_color, :string, default: "color-mix(in srgb, var(--destructive) 8%, transparent)",
                                            doc: "The band behind the error region, drawn at half opacity."
      option :highlight_border_color, :string, default: "color-mix(in srgb, var(--destructive) 25%, transparent)",
                                              doc: "The dotted edges of that band."
      option :text_color, :string, default: "var(--card-foreground)", doc: "The colour the badge icon draws in (currentColor)."
      option :muted_text_color, :string, default: "var(--muted-foreground)", doc: "The header, axis labels and footer text."
      option :badge_text, :string, default: "5xx", doc: "The words in the badge."
      option :header_text, :string, default: "api / api/error rate / error rate", doc: "The words beside the badge."
      option :footer_text, :string, default: "Investigate 12h ago / now", doc: "The words in the footer card."
      option :y_axis_labels, ActiveModel::Type::Value.new, default: [ "40%", "20%", "0%" ].freeze,
                                                           doc: "The three grid lines' labels, top to bottom."
      option :x_axis_labels, ActiveModel::Type::Value.new, default: [ "12h ago", "now" ].freeze,
                                                           doc: "The time axis's start and end labels."
      option :data_points, ActiveModel::Type::Value.new, default: DEFAULT_DATA_POINTS,
                                                         doc: "The line's points, { x:, y: } in the 450 by 185 drawing."
      option :error_region, ActiveModel::Type::Value.new, default: { start: 205, end: 355 }.freeze,
                                                          doc: "{ start:, end: } in x: the stretch drawn red over the band."
      option :show_highlight_area, :boolean, default: true, doc: "Whether the band, its edges and the red stretch are drawn."

      renders_one :badge_icon, doc: "SVG markup drawn in the badge from (19, 18), in text_color as currentColor."

      part "cult-ui-illustration-graph", "The SVG root"

      private

      # Asked for once: poetry_instance_id answers a new id on every call.
      def base_id = @base_id ||= poetry_instance_id("cult-ui-illustration-graph")

      def footer_shadow_id = "#{base_id}-drop-shadow-footer"

      def chart_shadow_id = "#{base_id}-drop-shadow-chart"

      def full_path = line_path(points)

      def error_path = line_path(points.select { |x, _| x.between?(region_start, region_end) })

      def points = @points ||= Array(data_points).map { |point| [ coordinate(point, :x), coordinate(point, :y) ] }

      def line_path(coordinates)
        coordinates.each_with_index.map { |(x, y), index| "#{index.zero? ? "M" : "L"}#{x} #{y}" }.join(" ")
      end

      def region_start = coordinate(error_region, :start)

      def region_end = coordinate(error_region, :end)

      def coordinate(hash, key) = hash[key] || hash[key.to_s]

      def show_badge_icon? = badge_icon? && text_color.present?

      # The footer mark's dots are the muted foreground at 45, 65 or 100%.
      def dot_fill(strength)
        strength == 100 ? "var(--muted-foreground)" : "color-mix(in srgb, var(--muted-foreground) #{strength}%, transparent)"
      end
    end
  end
end
