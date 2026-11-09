# frozen_string_literal: true

module Community
  module AssistantUiElementsActivityGraph
    # A titled card of runs as a calendar of cells: one column per week
    # starting on Monday, from the week holding start: through end_date:,
    # each day shaded by one of five levels, with Tue/Thu/Sat beside the
    # rows and a less-to-more legend. The server lays out the grid and
    # classifies every day the way the heat-graph package does: cells run
    # from the Monday on or before start: to end_date: (none after it), and
    # a count's level is ceil(count / max * 4) against the busiest day shown,
    # zero for none. The weeks sit in a reversed scroller, so a narrow card
    # opens on the newest ones.
    #
    # Adapted from @assistant-ui/elements-activity-graph (MIT, Copyright (c)
    # 2026 AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui,
    # and the headless heat-graph package it renders (MIT, AgentbaseAI).
    #
    # @example Runs over half a year
    #   <%= assistant_ui_elements_activity_graph(data: @days, start: "2026-05-11", end_date: "2026-11-08",
    #                                            title: "Runs", total: "1,284 runs") %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_activity_graph

      LEVELS = 5
      MONTH_SHORT = %w[Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec].freeze
      DAY_SHORT = %w[Sun Mon Tue Wed Thu Fri Sat].freeze
      # Row order for a Monday week start, as Date#wday values.
      DAY_ROWS = [ 1, 2, 3, 4, 5, 6, 0 ].freeze
      ISO_DAY = /\A\d{4}-\d{2}-\d{2}\z/

      AGENT_RULES = [
        "data: is one { date:, count: } per day; days missing from it count zero, and counts on the same day add up.",
        "start: and end_date: are the first and last days shown (the original's end, a Ruby keyword, is end_date:).",
        "total: is the text shown beside the title, already formatted by the host."
      ].freeze

      option :data, ActiveModel::Type::Value.new, default: [].freeze,
                    doc: "Days of activity: an array of { date:, count: } hashes (string or symbol keys; a Date, Time or YYYY-MM-DD string)."
      option :start, ActiveModel::Type::Value.new, doc: "The first day shown; the grid starts on the Monday on or before it. 364 days before end_date: when omitted."
      option :end_date, ActiveModel::Type::Value.new, doc: "The last day shown (the original's end:); today (Date.current) when omitted."
      option :title, :string, default: "", doc: "The heading over the graph."
      option :total, :string, default: "", doc: "The summary beside the heading, in mono (e.g. \"1,284 runs\")."

      part "assistant-ui-elements-activity-graph", "The paper card: heading, graph and legend"
      part "assistant-ui-elements-activity-graph-header", "The title and total row"
      part "assistant-ui-elements-activity-graph-days", "The weekday labels beside the rows"
      part "assistant-ui-elements-activity-graph-scroller", "The reversed sideways scroller that opens on the newest weeks"
      part "assistant-ui-elements-activity-graph-grid", "The grid of days, one column per week"
      part "assistant-ui-elements-activity-graph-cell", "One day's cell",
           states: { "data-level" => { condition: "always - the day's level", values: %w[0 1 2 3 4] } }
      part "assistant-ui-elements-activity-graph-legend", "The less-to-more scale of levels"

      private

      def mono = Community::AssistantUiElementsSurfacesHelper::MONO

      def last_day = @last_day ||= to_day(end_date) || Date.current

      # The Monday on or before the first day.
      def first_day
        @first_day ||= begin
          day = to_day(start) || (last_day - 364)
          day - ((day.wday - 1) % 7)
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
          days = first_day <= last_day ? (first_day..last_day).to_a : []
          max = days.map { counts[it] }.max || 0
          days.map { |day| { date: day, count: tidy(counts[day]), level: classify(counts[day], max) } }
        end
      end

      def total_weeks = (cells.size + 6) / 7

      def classify(count, max)
        return 0 if max <= 0 || count <= 0

        [ (count.to_f / max * (LEVELS - 1)).ceil, LEVELS - 1 ].min
      end

      # The package labels every row; the original prints odd rows only.
      def day_labels = DAY_ROWS.each_with_index.map { |wday, row| row.odd? ? DAY_SHORT[wday] : "" }

      def grid_style = "grid-template-columns: repeat(#{total_weeks}, 1fr); grid-template-rows: repeat(7, 1fr)"

      def short_date(day) = "#{MONTH_SHORT[day.month - 1]} #{day.day}, #{day.year}"

      def cell_label(cell)
        t("community.assistant_ui_elements_activity_graph.cell", count: cell[:count], date: short_date(cell[:date]),
          default: "%{count} on %{date}")
      end

      def cell_attributes(cell)
        label = cell_label(cell)
        { "data-slot" => "assistant-ui-elements-activity-graph-cell", class: css(:"cell_#{cell[:level]}"), role: "img",
          title: label, "aria-label" => label, "data-level" => cell[:level], "data-date" => cell[:date].iso8601 }
      end

      def to_day(value)
        case value
        when nil, "" then nil
        when Date, Time then value.to_date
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
