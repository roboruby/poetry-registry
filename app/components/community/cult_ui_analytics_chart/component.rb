# frozen_string_literal: true

module Community
  module CultUiAnalyticsChart
    # A line chart of values over dates with a tooltip card at its points.
    # The server draws it as an SVG 600 units wide: grid lines, the line
    # stroked with a gradient from left to right, and a dot at each point
    # coloured along a seven-step palette, each value scaled between the
    # lowest and the highest. Every point has a card (its date, its label
    # on a chip tinted with its colour, its value and unit) above it, or
    # below it when the point sits in the top 45% of the plot, joined to
    # the point by a ring that takes the dot's place. Pinned cards show
    # from the start; pointing at the chart shows the card of the point
    # nearest the pointer, and the points take keyboard focus, which shows
    # a card the same way. The grid fades in, the line draws itself, the
    # dots and the pinned cards follow; reduced motion shows the drawn
    # chart at once.
    #
    # Adapted from cult-ui's analytics-chart (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui. The
    # original measures its box in the browser to place the cards; here
    # each card is placed by its point as a fraction of the box, written in
    # a <style> block built from numbers alone that carries the page's
    # Content Security Policy nonce, and the original's point names are
    # Ruby's (gradient_stops:, dot_colors:, grid_lines:, pinned_indices:,
    # value_label:).
    #
    # @example Weekly signups, the second and the last point pinned
    #   <%= cult_ui_analytics_chart(data: @weeks.map { |week| { date: week.starts_on, label: "organic", value: week.signups } },
    #                               value_label: "signups", pinned_indices: [ 1, @weeks.size - 1 ]) %>
    class Component < Poetry::Core::Component
      helper :cult_ui_analytics_chart

      # The drawing's width in view box units; its height is height:.
      VIEW_WIDTH = 600
      # The room round the plot, in view box units.
      PADDING = { top: 48, right: 48, bottom: 36, left: 48 }.freeze
      # The original's sample: seven months of clicks.
      DEFAULT_DATA = [
        { date: "2023-09-10", label: "buy-it-now", value: 8420 },
        { date: "2023-10-15", label: "buy-it-now", value: 12_891 },
        { date: "2023-12-10", label: "buy-it-now", value: 21_291 },
        { date: "2024-01-20", label: "buy-it-now", value: 28_530 },
        { date: "2024-02-15", label: "buy-it-now", value: 30_102 },
        { date: "2024-03-10", label: "buy-it-now", value: 33_847 },
        { date: "2024-04-10", label: "buy-it-now", value: 40_171 }
      ].map(&:freeze).freeze
      # The line's colours from left to right: orange through yellow to green.
      DEFAULT_GRADIENT = [
        { offset: "0%", color: "#FF975C" },
        { offset: "33%", color: "#E9EB4E" },
        { offset: "66%", color: "#9AE13E" },
        { offset: "100%", color: "#35C442" }
      ].map(&:freeze).freeze
      # The dots' colours, first point to last, picked by position.
      PALETTE = %w[#FF975C #EDBE4D #CBE749 #A8E040 #7DD83C #5CCC41 #35C442].freeze
      # How near the pointer must come to a point along x, in view box units.
      REACH = 48
      # A point above this share of the plot shows its card below it.
      FLIP = 0.45

      # One point of the chart, placed and formatted.
      Point = Data.define(:index, :x, :y, :label, :value, :date_text, :value_text, :color, :side)

      AGENT_RULES = [
        "data: is one { date:, label:, value: } per point, oldest first; date: is a Date or YYYY-MM-DD, value: a number.",
        "pinned_indices: are the points whose cards show from the start: the third and the last by default " \
        "(both of two, the one of one).",
        "The line's gradient and the dots' palette are the item's own colours; pass gradient_stops: and dot_colors: " \
        "(any CSS colour, var(--chart-1) included) to wear the theme's."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-analytics-chart" do
            register
            action :move, on: :mousemove
            action :leave, on: :mouseleave
            action :dismiss, on: :keydown, at: :window
          end
        end
        on(:svg) { controller(:"community--cult-ui-analytics-chart") { target :svg } }
        on(:dot) { controller(:"community--cult-ui-analytics-chart") { target :dot } }
        on :points do
          behavior :roving_focus, orientation: "horizontal", loop: false
          controller :"community--cult-ui-analytics-chart" do
            action :focus_point, on: :focusin
            action :blur_point, on: :focusout
          end
        end
        on(:point) { controller(:"community--cult-ui-analytics-chart") { target :point } }
      end

      option :data, ActiveModel::Type::Value.new, default: DEFAULT_DATA,
                                                  doc: "The points, oldest first: an array of { date:, label:, value: } hashes."
      option :gradient_stops, ActiveModel::Type::Value.new, default: DEFAULT_GRADIENT,
                                                            doc: "The line's colours: an array of { offset:, color: } " \
                                                                 "hashes, offset a percentage across the line."
      option :dot_colors, ActiveModel::Type::Value.new,
             doc: "Colours for the dots and cards by index; a point without one takes the palette's colour for its place."
      option :grid_lines, :integer, default: 5, doc: "The number of grid lines, from the top of the plot to its bottom."
      option :height, :integer, default: 280, doc: "The drawing's height in view box units, beside its width of 600."
      option :pinned_indices, ActiveModel::Type::Value.new,
             doc: "The indices of the points whose cards show from the start; the third and the last when omitted."
      option :value_label, :string, default: "clicks", doc: "The unit written after each value in the cards."

      validates :grid_lines, numericality: { greater_than_or_equal_to: 0 }
      validates :height, numericality: { greater_than: PADDING[:top] + PADDING[:bottom] }

      part "cult-ui-analytics-chart", "The chart's box, as wide as its container up to 600px, named for assistive technology"
      part "cult-ui-analytics-chart-svg", "The drawing: grid lines, the line and the dots, scaled to the box's width"
      part "cult-ui-analytics-chart-grid-line", "One grid line, in the border colour"
      part "cult-ui-analytics-chart-line", "The line through the points, stroked with the gradient"
      part "cult-ui-analytics-chart-dot", "One point's dot",
           states: { "data-active" => "the point's card shows; the dot gives way to the card's ring" }
      part "cult-ui-analytics-chart-points", "The layer of cards over the drawing, one keyboard stop moved by the arrow keys"
      part "cult-ui-analytics-chart-point", "One point's ring and card, centred on the point and named with its date and value",
           states: {
             "data-pinned" => "the card shows from the start",
             "data-active" => "the card shows: pinned, pointed at or focused",
             "data-raised" => "pointed at or focused: the card lies over the pinned ones"
           }
      part "cult-ui-analytics-chart-card", "The card: the date over the label chip and the value",
           states: { "data-side" => { condition: "always - where the card sits from its point", values: %w[top bottom] } }
      part "cult-ui-analytics-chart-date", "The card's date, as Sun, Dec 10, 2023"
      part "cult-ui-analytics-chart-chip", "The point's label on a tint of its colour"
      part "cult-ui-analytics-chart-amount", "The value with thousands separators, and the unit"

      # The points, placed in the view box as the original places them.
      #
      # @return [Array<Point>]
      def points
        @points ||= begin
          rows = Array(data).map { |row| row.to_h.symbolize_keys }
          values = rows.map { |row| number_of(row[:value]) }
          low, high = values.map(&:to_f).minmax
          range = high.to_f - low.to_f
          range = 1.0 if range.zero?
          rows.each_with_index.map do |row, index|
            value = values[index]
            x = PADDING[:left] + ((index.to_f / [ rows.size - 1, 1 ].max) * plot_width)
            y = PADDING[:top] + plot_height - (((value.to_f - low) / range) * plot_height)
            Point.new(index:, x:, y:, label: row[:label].to_s, value:, date_text: date_text(row[:date]),
                      value_text: value_text(value), color: dot_color(index, rows.size),
                      side: y < PADDING[:top] + (plot_height * FLIP) ? "bottom" : "top")
          end
        end
      end

      # The indices whose cards show from the start: the ones given, else
      # the third and the last, both of two, or the one of one.
      #
      # @return [Array<Integer>]
      def pinned
        @pinned ||= if !pinned_indices.nil? then Array(pinned_indices).map(&:to_i)
        elsif points.size >= 3 then [ 2, points.size - 1 ]
        elsif points.size == 2 then [ 0, 1 ]
        else [ 0 ]
        end
      end

      # The root: a named group, and the name its <style> block is scoped to.
      # @api private
      def root_attributes
        super({ "role" => "group", "aria-label" => t("community.cult_ui_analytics_chart.label", default: "Analytics line chart"),
                "data-cult-ui-analytics-chart-layout" => layout_name })
      end

      private

      def plot_width = VIEW_WIDTH - PADDING[:left] - PADDING[:right]

      def plot_height = height - PADDING[:top] - PADDING[:bottom]

      # Each grid line's y, from the top of the plot to its bottom.
      def grid_ys
        (0...grid_lines).map { |index| PADDING[:top] + ((index.to_f / [ grid_lines - 1, 1 ].max) * plot_height) }
      end

      # The line's path, each coordinate to one decimal place as the
      # original rounds it.
      def path_data
        points.map { |point| "#{point.index.zero? ? "M" : "L"}#{fixed(point.x)},#{fixed(point.y)}" }.join(" ")
      end

      # The line's length, rounded up: the dash the drawing animates. Added
      # one segment at a time as the original adds them (sum would
      # compensate the rounding and could land on another whole number).
      def path_length
        @path_length ||= points.each_cons(2).inject(0.0) do |length, (a, b)|
          across = b.x - a.x
          down = b.y - a.y
          length + Math.sqrt((across * across) + (down * down))
        end.ceil
      end

      def stops
        Array(gradient_stops).map { |stop| stop.to_h.symbolize_keys }
      end

      def gradient_id = @gradient_id ||= "#{poetry_instance_id("cult-ui-analytics-chart")}-gradient"

      def pinned?(point) = pinned.include?(point.index)

      def dot_attributes(point)
        attrs = { "data-index" => point.index, "cx" => number(point.x), "cy" => number(point.y), "r" => 4,
                  "fill" => point.color, "stroke-width" => 2.5 }
        attrs["data-active"] = "" if pinned?(point)
        element_attributes(:dot, attrs)
      end

      # A point's ring and card: the first point holds the tab stop.
      def point_attributes(point)
        attrs = { "data-index" => point.index, "data-x" => number(point.x), "role" => "img", "aria-label" => point_label(point),
                  "tabindex" => point.index.zero? ? 0 : -1, "data-poetry-collection-item" => "" }
        attrs.merge!("data-pinned" => "", "data-active" => "") if pinned?(point)
        element_attributes(:point, attrs)
      end

      def point_label(point)
        t("community.cult_ui_analytics_chart.point", date: point.date_text, label: point.label,
                                                     value: "#{point.value_text} #{value_label}", default: "%{date}: %{label}, %{value}")
      end

      # A dot's colour: its own from dot_colors:, else the palette's step
      # for its place along the line.
      def dot_color(index, count)
        own = Array(dot_colors)[index]
        return own.to_s if own.present?

        share = count <= 1 ? 1.0 : index.to_f / (count - 1)
        PALETTE[[ (share * (PALETTE.size - 1)).round, PALETTE.size - 1 ].min]
      end

      # The date as en-US writes it with a short weekday and month: Sun, Dec 10, 2023.
      def date_text(value)
        day = case value
        when Date then value
        when Time, DateTime then value.to_date
        else Date.iso8601(value.to_s)
        end
        day.strftime("%a, %b %-d, %Y")
      end

      # The value as en-US writes a number: thousands separated, at most
      # three decimals, rounded half away from zero.
      def value_text(value)
        exact = value.to_r.round(3, half: :up)
        whole = exact.abs.floor
        thousandths = ((exact.abs - whole) * 1000).round
        text = whole.to_s.reverse.scan(/\d{1,3}/).join(",").reverse
        text = "#{text}.#{format("%03d", thousandths).sub(/0+\z/, "")}" if thousandths.positive?
        exact.negative? ? "-#{text}" : text
      end

      def number_of(value)
        value.is_a?(Numeric) ? value : Float(value.to_s)
      end

      # JavaScript's toFixed(1): the nearest tenth, a tie away from zero.
      def fixed(value)
        tenths = (value.to_r * 10).round(half: :up)
        "#{"-" if tenths.negative?}#{tenths.abs / 10}.#{tenths.abs % 10}"
      end

      # A coordinate as JavaScript prints a number: 97, or 215.73333333333332.
      def number(value)
        value = value.to_f
        value == value.round ? value.round.to_s : value.to_s
      end

      def percent(share)
        "#{format("%.4f", share * 100).sub(/0+\z/, "").delete_suffix(".")}%"
      end

      # The rules that place each card by its point and time the entrance:
      # the line's length, each grid line's delay, each card's place as a
      # share of the box. Numbers alone. The dots and the pinned cards fade
      # in at once, as on the original's page.
      def layout_css
        scope = %([data-cult-ui-analytics-chart-layout="#{layout_name}"])
        rules = [ "#{scope}{--cult-ui-analytics-chart-length:#{path_length}px}" ]
        grid_ys.each_index do |index|
          rules << %(#{scope} [data-slot="cult-ui-analytics-chart-grid-line"][data-index="#{index}"]{animation-delay:#{80 + (index * 50)}ms})
        end
        points.each do |point|
          rules << %(#{scope} [data-slot="cult-ui-analytics-chart-point"][data-index="#{point.index}"]) +
                   "{left:#{percent(point.x / VIEW_WIDTH)};top:#{percent(point.y / height)}}"
        end
        rules.join("\n")
      end

      def layout_style
        element_tag(:style, layout_css.html_safe, nonce: style_nonce) # rubocop:disable Rails/OutputSafety -- built from numbers alone
      end

      # Named for the geometry, so a render names it the same every time.
      def layout_name
        @layout_name ||= Digest::SHA256.hexdigest([ height, grid_lines, path_length, points.map { [ it.x, it.y ] } ].inspect)[0, 12]
      end

      # The nonce of the page's Content Security Policy for the <style>
      # block: nil where the app sets no policy, and where the render has no
      # request or session to keep one in (a broadcast rendered in a job).
      def style_nonce
        return unless helpers.respond_to?(:content_security_policy_nonce) && helpers.try(:request)

        helpers.content_security_policy_nonce
      rescue ActionDispatch::Request::Session::DisabledSessionError
        nil
      end
    end
  end
end
