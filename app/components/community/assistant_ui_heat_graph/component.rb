# frozen_string_literal: true

module Community
  module AssistantUiHeatGraph
    # A GitHub-style activity heatmap: a year of days, one column per week
    # starting on Monday, each square shaded by one of five levels, with
    # month labels above, Mon/Wed/Fri/Sun beside, and a Less-to-More legend.
    # The server lays out the grid and classifies every day the way the
    # heat-graph package does: from the Monday of the week holding the day
    # 364 days before end_date, through end_date (no cells after it); a
    # count's level is ceil(count / max * 4), zero for none. Hovering or
    # focusing a square shows a tooltip over it; arrow keys move between
    # days, Escape closes it.
    #
    # Adapted from assistant-ui's heat-graph (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui, and
    # the headless heat-graph package it renders (MIT, AgentbaseAI).
    #
    # @example Commits for the past year
    #   <%= assistant_ui_heat_graph(data: @days.map { |day| { date: day.date, count: day.commits } }) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_heat_graph

      LEVELS = 5
      MONTH_SHORT = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec].freeze
      DAY_SHORT = %w[Sun Mon Tue Wed Thu Fri Sat].freeze
      # Row order for a Monday week start, as Date#wday values.
      DAY_ROWS = [ 1, 2, 3, 4, 5, 6, 0 ].freeze
      ISO_DAY = /\A\d{4}-\d{2}-\d{2}\z/

      AGENT_RULES = [
        "data: is one { date:, count: } per day; days missing from it count zero, and counts on the same day add up.",
        "end_date: is the last day shown (today by default); the graph covers the 52 weeks before it."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--assistant-ui-heat-graph" do
            register
            action :dismiss, on: :keydown, at: :window
          end
        end
        on :scroller do
          controller(:"community--assistant-ui-heat-graph") { action :reposition, on: :scroll }
        end
        on :grid do
          controller :"community--assistant-ui-heat-graph" do
            target :grid
            action :enter, on: %i[mouseover focusin]
            action :leave, on: %i[mouseout focusout]
            action :navigate, on: :keydown
          end
        end
        on(:tooltip) { controller(:"community--assistant-ui-heat-graph") { target :tooltip } }
        on(:tooltip_count) { controller(:"community--assistant-ui-heat-graph") { target :count } }
        on(:tooltip_date) { controller(:"community--assistant-ui-heat-graph") { target :date } }
      end

      option :data, ActiveModel::Type::Value.new, default: [].freeze,
                    doc: "Days of activity: an array of { date:, count: } hashes (string or symbol keys; a Date, Time or YYYY-MM-DD string)."
      option :end_date, ActiveModel::Type::Value.new, doc: "The last day shown; today (Date.current) when omitted."

      part "assistant-ui-heat-graph", "The root column: the scrolling graph, the legend and the tooltip"
      part "assistant-ui-heat-graph-scroller", "The sideways scroller that keeps the newest weeks in view"
      part "assistant-ui-heat-graph-months", "The month labels over the weeks they start"
      part "assistant-ui-heat-graph-days", "The weekday labels beside the rows"
      part "assistant-ui-heat-graph-grid", "The grid of days, one column per week"
      part "assistant-ui-heat-graph-cell", "One day's square",
           states: { "data-level" => { condition: "always - the day's level", values: %w[0 1 2 3 4] } }
      part "assistant-ui-heat-graph-legend", "The Less-to-More scale of levels"
      part "assistant-ui-heat-graph-tooltip", "The tooltip over the hovered or focused day"

      private

      def last_day = @last_day ||= to_day(end_date) || Date.current

      # The Monday on or before the day 364 days before the end.
      def first_day
        @first_day ||= begin
          start = last_day - 364
          start - ((start.wday - 1) % 7)
        end
      end

      # Every day of the grid, in order, with its count and level.
      def cells
        @cells ||= begin
          counts = Hash.new(0)
          Array(data).each do |point|
            point = point.to_h.symbolize_keys
            day = to_day(point[:date]) or next
            counts[day] += point[:count] || 0
          end
          days = (first_day..last_day).to_a
          max = days.map { counts[it] }.max || 0
          days.each_with_index.map do |day, index|
            count = counts[day]
            { date: day, count: tidy(count), level: classify(count, max), column: index / 7, row: index % 7 }
          end
        end
      end

      def total_weeks = cells.last[:column] + 1

      # The levels the data reaches, as the package's legend shows them.
      def levels = (cells.map { it[:level] }.max || 0) + 1

      def classify(count, max)
        return 0 if max <= 0 || count <= 0

        [ (count.to_f / max * (LEVELS - 1)).ceil, LEVELS - 1 ].min
      end

      # A month is labelled over the first week that starts in it, when a
      # whole week of it still fits before the end.
      def month_labels
        cells.select { it[:row].zero? && it[:date].day <= 7 && it[:date] + 7 <= last_day }
             .map { [ it[:column], MONTH_SHORT[it[:date].month - 1] ] }
      end

      def day_labels = DAY_ROWS.each_with_index.map { |wday, row| row.even? ? DAY_SHORT[wday] : "" }

      def grid_style = "grid-template-columns: repeat(#{total_weeks}, 1fr); grid-template-rows: repeat(7, 1fr)"

      def months_style = "grid-template-columns: repeat(#{total_weeks}, 1fr); grid-template-rows: auto"

      def short_date(day) = "#{MONTH_SHORT[day.month - 1]} #{day.day}, #{day.year}"

      def contributions(count) = t("community.assistant_ui_heat_graph.contributions", count: count, default: "%{count} contributions")

      def cell_label(cell)
        t("community.assistant_ui_heat_graph.cell", contributions: contributions(cell[:count]), date: short_date(cell[:date]),
          default: "%{contributions} on %{date}")
      end

      # The newest day takes the tab stop.
      def cell_attributes(cell)
        { "data-slot" => "assistant-ui-heat-graph-cell", class: css(:"cell_#{cell[:level]}"), role: "img",
          tabindex: cell.equal?(cells.last) ? 0 : -1, "aria-label" => cell_label(cell),
          "data-level" => cell[:level], "data-count" => cell[:count], "data-contributions" => contributions(cell[:count]),
          "data-date" => short_date(cell[:date]) }
      end

      def to_day(value)
        case value
        when nil then nil
        when Date then value.to_date
        when Time then value.to_date
        else
          string = value.to_s
          string.match?(ISO_DAY) ? Date.iso8601(string) : Time.zone.parse(string)&.to_date
        end
      rescue ArgumentError, Date::Error
        nil
      end

      # 5.0 reads as 5, the way JavaScript prints it.
      def tidy(count) = count.is_a?(Float) && count == count.floor ? count.to_i : count
    end
  end
end
