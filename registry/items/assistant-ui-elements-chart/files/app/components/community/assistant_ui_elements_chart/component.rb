# frozen_string_literal: true

module Community
  module AssistantUiElementsChart
    # A paper card with a mono label, an optional delta, a large value and a
    # plain inline-SVG sparkline drawn as an area, a line or bars. The server
    # computes the original's geometry (300 x 88 box, 6 padding, the scale
    # over all points, the x step, the polyline, the area path, bars of
    # max(2, step * 0.55) and a dot on the last shown point) and the delta's
    # trend. The last point or bar takes the theme's chart-2; bars fade in
    # 40 ms apart.
    #
    # Adapted from @assistant-ui/elements-chart (MIT, Copyright (c) 2026
    # AgentbaseAI Inc.), https://github.com/assistant-ui/assistant-ui
    #
    # @example Revenue as an area
    #   <%= assistant_ui_elements_chart(label: "Revenue", value: "$48.2k", delta: "+12.4%",
    #                                   points: [12, 14, 13, 18, 21, 24], visible_count: 6) %>
    class Component < Poetry::Core::Component
      helper :assistant_ui_elements_chart

      W = 300
      H = 88
      PAD = 6
      VARIANTS = %w[area line bars].freeze
      TRENDS = %w[up down flat].freeze
      RANGE = Community::AssistantUiElementsRangeHelper

      AGENT_RULES = [
        "points: is an array of numbers; visible_count: draws the first n of them on a scale that spans all of them.",
        "delta: is host-formatted text; trend: overrides the direction read from it; up_is_good: false makes a rise bad news."
      ].freeze

      option :label, :string, doc: "The mono caption at the top left."
      option :value, :string, doc: "The large figure under the caption, already formatted."
      option :points, ActiveModel::Type::Value.new, default: [].freeze, doc: "The numbers to plot."
      option :visible_count, :integer, default: 0, doc: "How many leading points to draw (clamped to 1..points.length)."
      option :delta, :string, doc: "The change beside the label, as text (e.g. \"+12.4%\")."
      option :variant, :string, default: "area", values: VARIANTS, doc: "area, line or bars."
      option :trend, :string, values: TRENDS, doc: "The direction delta moved in; read from delta when omitted."
      option :up_is_good, :boolean, default: true, doc: "Whether a rise is good news (revenue) or bad (latency)."

      part "assistant-ui-elements-chart", "The paper card"
      part "assistant-ui-elements-chart-header", "The label and delta row"
      part "assistant-ui-elements-chart-label", "The mono label"
      part "assistant-ui-elements-chart-delta", "The change text",
           states: { "data-trend" => { condition: "when delta is given", values: TRENDS } }
      part "assistant-ui-elements-chart-value", "The large figure"
      part "assistant-ui-elements-chart-svg", "The sparkline"
      part "assistant-ui-elements-chart-baseline", "The faint line along the bottom"
      part "assistant-ui-elements-chart-area", "The tinted area under the line"
      part "assistant-ui-elements-chart-line", "The polyline"
      part "assistant-ui-elements-chart-dot", "The dot on the last shown point"
      part "assistant-ui-elements-chart-bar", "One bar"

      private

      def pts = @pts ||= Array(points).map { it.is_a?(Numeric) ? it : 0 }

      def shown = @shown ||= RANGE.take(pts, RANGE.clamp(visible_count, 1, pts.length))

      def lo = [ pts.min || 0, 0 ].min
      def hi = [ pts.max || 1, 1 ].max

      def y_of(val)
        span = hi - lo
        span = 1 if span.zero?
        H - PAD - (val - lo).fdiv(span) * (H - PAD * 2)
      end

      def step = @step ||= pts.length > 1 ? (W - PAD * 2).fdiv(pts.length - 1) : 0
      def x_of(index) = PAD + index * step

      # JavaScript prints 5.0 as 5.
      def num(number)
        number = number.to_f
        number == number.floor ? number.to_i : number.round(6)
      end

      def coords = @coords ||= shown.each_with_index.map { |val, i| [ x_of(i), y_of(val) ] }

      def line_points = coords.map { |x, y| "#{num(x)},#{num(y)}" }.join(" ")

      def last = coords.last

      def area_path
        return "" unless last

        "M #{PAD},#{H - PAD} #{coords.map { |x, y| "L #{num(x)},#{num(y)}" }.join(' ')} L #{num(last[0])},#{H - PAD} Z"
      end

      def bar_width = [ 2, step * 0.55 ].max

      def bars
        shown.each_with_index.map do |val, i|
          top = y_of(val)
          { x: num(x_of(i) - bar_width / 2), y: num(top), width: num(bar_width), height: num([ 1, H - PAD - top ].max), index: i }
        end
      end

      def direction
        return trend if trend.present?
        return nil if delta.nil?

        if delta.match?(/\d/) && !delta.match?(/[1-9]/) then "flat"
        elsif delta.match?(/\A\s*[-−–]/) then "down"
        else "up"
        end
      end

      def good
        return nil unless %w[up down].include?(direction)

        (direction == "up") == up_is_good
      end

      def delta_class
        tone = case good
        when nil then "text-muted-foreground"
        when true then "text-success"
        else "text-destructive"
        end
        "#{mono} tabular-nums #{tone}"
      end

      def mono = Community::AssistantUiElementsSurfacesHelper::MONO

      def bar_class(index)
        index == shown.length - 1 ? css(:bar_last) : css(:bar)
      end
    end
  end
end
