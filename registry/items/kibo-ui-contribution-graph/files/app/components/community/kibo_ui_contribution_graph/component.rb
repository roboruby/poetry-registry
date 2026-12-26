# frozen_string_literal: true

module Community
  module KiboUiContributionGraph
    # A year of daily activity as a grid of squares, one column per week,
    # each square shaded by its level, with month labels above and a footer
    # holding the total and a less-to-more legend. Missing days between the
    # first and last activity render empty; each square carries its date
    # and count for assistive technology and as a tooltip.
    #
    # Adapted from Kibo UI's contribution-graph (MIT, Copyright (c) 2023
    # Present shadcnblocks), https://github.com/shadcnblocks/kibo. The
    # React version composes context-driven parts; this one renders the
    # whole graph on the server as one SVG.
    #
    # @example Commits this year
    #   <%= kibo_ui_contribution_graph(data: @days.map { |day| { date: day.date, count: day.commits, level: day.level } }) %>
    class Component < Poetry::Core::Component
      helper :kibo_ui_contribution_graph

      # A month label needs this many weeks of room before the next one.
      MIN_LABEL_WEEKS = 3
      LABEL_MARGIN = 8

      AGENT_RULES = [
        "data: is one { date:, count:, level: } per day with activity; level runs 0 to max_level: and sets the shade.",
        "The graph names itself and each square for screen readers; say in the surrounding text what the activity is."
      ].freeze

      option :data, ActiveModel::Type::Value.new, default: [].freeze, doc: "Days of activity: an array of { date:, count:, level: } hashes."
      option :max_level, :integer, default: 4, doc: "The highest level; levels shade from 0 (none) to this."
      option :week_start, :integer, default: 0, doc: "The first day of each column: 0 is Sunday, 1 Monday."
      option :block_size, :integer, default: 12, doc: "A square's side, in pixels."
      option :block_margin, :integer, default: 4, doc: "The gap between squares, in pixels."
      option :block_radius, :integer, default: 2, doc: "A square's corner radius, in pixels."
      option :font_size, :integer, default: 14, doc: "The labels' font size, in pixels."
      option :total_count, :integer, doc: "The total shown in the footer; the sum of the counts when omitted."
      option :hide_month_labels, :boolean, default: false, doc: "Leaves the month labels out."
      option :hide_footer, :boolean, default: false, doc: "Leaves the total and the legend out."

      validates :week_start, inclusion: { in: 0..6 }
      validates :max_level, numericality: { greater_than_or_equal_to: 1 }
      validate :levels_in_range

      part "kibo-ui-contribution-graph", "The root column: the calendar over the footer"
      part "kibo-ui-contribution-graph-calendar", "The scrolling frame around the SVG grid"
      part "kibo-ui-contribution-graph-block", "One day's square",
           states: { "data-level" => { condition: "always - the day's level", values: %w[0 1 2 3 4] } }
      part "kibo-ui-contribution-graph-footer", "The row holding the total and the legend"
      part "kibo-ui-contribution-graph-total", "The total activity for the year"
      part "kibo-ui-contribution-graph-legend", "The less-to-more scale of shades"

      private

      # The days, gaps filled, padded at the front to the week's start and
      # cut into weeks of seven.
      def weeks
        @weeks ||= begin
          days = filled_days
          if days.empty?
            []
          else
            padding = (days.first[:date].wday - week_start) % 7
            (Array.new(padding) + days).each_slice(7).map { |week| week + Array.new(7 - week.size) }
          end
        end
      end

      # [week index, label] for each month that starts a column, dropping a
      # first or last label with too little room.
      def month_labels
        labels = weeks.each_with_index.filter_map do |week, index|
          day = week.compact.first or next
          [ index, day[:date].month ]
        end.chunk_while { |a, b| a.last == b.last }.map(&:first)
        labels.each_with_index.select do |(index, _), position|
          if position.zero? then labels[1] && labels[1].first - index >= MIN_LABEL_WEEKS
          elsif position == labels.size - 1 then weeks.size - index >= MIN_LABEL_WEEKS
          else true
          end
        end.map { |(index, month), _| [ index, I18n.t("date.abbr_month_names")[month] ] }
      end

      def label_height = font_size + LABEL_MARGIN

      def width = [ (weeks.size * step) - block_margin, 0 ].max

      def height = label_height + (step * 7) - block_margin

      def step = block_size + block_margin

      # The year the graph covers, from its first day.
      def year = filled_days.first&.dig(:date)&.year || Date.current.year

      def total = total_count || filled_days.sum { it[:count] }

      # A square's accessible name.
      def block_label(day)
        t("community.kibo_ui_contribution_graph.block", activities: "#{day[:count]} #{"activity".pluralize(day[:count])}",
          date: day[:date].strftime("%B %-d, %Y"), default: "%{activities} on %{date}")
      end

      # Every day from the first activity to the last, the missing ones at
      # level 0.
      def filled_days
        @filled_days ||= begin
          days = normalized
          if days.empty?
            []
          else
            by_date = days.index_by { it[:date] }
            (days.first[:date]..days.last[:date]).map { by_date[it] || { date: it, count: 0, level: 0 } }
          end
        end
      end

      def normalized
        Array(data).map do |day|
          day = day.to_h.symbolize_keys
          { date: day[:date].is_a?(Date) ? day[:date] : Date.parse(day[:date].to_s), count: day[:count].to_i, level: day[:level].to_i }
        end.sort_by { it[:date] }
      end

      def levels_in_range
        out = normalized.find { !(0..max_level).cover?(it[:level]) }
        errors.add(:data, "has level #{out[:level]} on #{out[:date]}, outside 0 to #{max_level}") if out
      end
    end
  end
end
