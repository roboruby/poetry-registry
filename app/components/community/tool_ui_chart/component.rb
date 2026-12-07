# frozen_string_literal: true

module Community
  module ToolUiChart
    # A chart in a card, fed by a tool's payload: a bar or line chart of
    # one or more series over an x key, with a title and description above
    # it, horizontal gridlines, both axes, a tooltip that follows the
    # pointer and an optional legend; a line's dots are hollow rings in its
    # colour. The chart itself is poetry-charts' server-rendered SVG.
    # clickable: true makes each bar and hovered point a target that
    # dispatches community--tool-ui-chart:data-point-click.
    #
    # Adapted from tool-ui's chart (MIT, Copyright (c) 2026 AgentbaseAI
    # Inc.), https://github.com/assistant-ui/assistant-ui.
    #
    # @example Revenue by month as bars
    #   <%= tool_ui_chart(type: :bar, title: "Revenue", x_key: "month", data: rows,
    #                     series: [{ key: "revenue", label: "Revenue" }]) %>
    class Component < Poetry::Core::Component
      helper :tool_ui_chart

      TYPES = %i[bar line].freeze

      # The chart draws in a fixed viewBox scaled to its frame. Sized to the
      # frame a max-w-xl card gives it (528 by 297, the frame's 16:9), its
      # 12px ticks and the original's pixel margins land one to one there.
      # A legend takes 28px of that box under the plot, and the original
      # keeps 5px under the legend.
      PLOT_WIDTH = 528
      PLOT_HEIGHT = 297
      LEGEND_HEIGHT = 28
      LEGEND_GAP = 5

      DEFAULT_COLORS = (1..5).map { |n| "var(--chart-#{n})" }.freeze

      AGENT_RULES = [
        "data: is an array of rows; every row carries x_key: (a string or number) and a number or nil for each series key.",
        "series: is an array of { key:, label:, color: }; color: wins over colors:, which is applied in order " \
        "and defaults to the theme's chart ramp.",
        "clickable: true dispatches community--tool-ui-chart:data-point-click with seriesKey, seriesLabel, " \
        "xValue, yValue, index and payload."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--tool-ui-chart", if: :clickable do
            register
            value :rows, from: :rows
            value :x_key, from: :x_key_name
            value :labels, from: :series_labels
            action :pick, on: :click
          end
        end
      end

      option :type, :symbol, required: true, doc: "The chart kind: bar or line."
      option :data, ActiveModel::Type::Value.new, required: true, doc: "The rows to plot, an array of hashes."
      option :x_key, :string, required: true, doc: "The row key the x axis reads."
      option :series, ActiveModel::Type::Value.new, required: true,
                      doc: "The series to plot, an array of { key:, label:, color: } hashes."
      option :id, :string, doc: "A stable id for the payload, also the chart's DOM id token."
      option :title, :string, doc: "The heading above the chart."
      option :description, :string, doc: "A muted line under the title."
      option :colors, ActiveModel::Type::Value.new,
                      doc: "A palette applied to the series in order; any CSS colours. Defaults to var(--chart-1..5)."
      option :show_legend, :boolean, default: false, doc: "Shows the series legend under the chart."
      option :show_grid, :boolean, default: true, doc: "Draws the horizontal gridlines."
      option :clickable, :boolean, default: false,
                         doc: "Makes bars and hovered points clickable, dispatching community--tool-ui-chart:data-point-click."

      validates :type, inclusion: { in: TYPES }

      part "tool-ui-chart", "The root holding the card"
      part "tool-ui-chart-plot", "The chart frame inside the card body",
           states: { "data-clickable" => "present when clickable: bars and points take a pointer cursor" }

      private

      def header? = title.present? || description.present?

      # The rows with string keys, the shape the chart and the click payload share.
      def rows = Array(data).map { |row| row.to_h.transform_keys(&:to_s) }

      def x_key_name = x_key.to_s

      def entries = Array(series).map { |entry| entry.to_h.transform_keys(&:to_sym) }

      def palette = Array(colors).presence || DEFAULT_COLORS

      # key => { label:, color: } - the series colour, else the palette's, in order.
      def chart_config
        entries.each_with_index.to_h do |entry, index|
          [ entry[:key].to_s, { label: entry[:label].to_s, color: entry[:color].presence || palette[index % palette.size] } ]
        end
      end

      def series_labels = entries.to_h { |entry| [ entry[:key].to_s, entry[:label].to_s ] }

      def chart_class = type == :bar ? Poetry::Charts::BarChart::Component : Poetry::Charts::LineChart::Component

      # The viewBox and margin: the legend's strip and the gap under it come
      # off the height, and the plot keeps no bottom margin of its own then.
      def plot_geometry
        return { width: PLOT_WIDTH, height: PLOT_HEIGHT } unless show_legend

        { width: PLOT_WIDTH, height: PLOT_HEIGHT - LEGEND_HEIGHT - LEGEND_GAP, margin: { bottom: 0 } }
      end
    end
  end
end
