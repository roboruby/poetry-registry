# frozen_string_literal: true

require "cgi/escape"
require "zlib"

module Community
  module MagicuiHighlighter
    # Inline text with a hand-drawn marker mark over it: a highlight
    # behind the words, or an underline, box, circle, strike-through,
    # cross or bracket drawn over them, stroked iterations: times like a
    # pen going over it again. The server draws the finished mark as an SVG
    # stretched over the text (the root is an inline-block, as in the
    # original, so it is one box however the words wrap), and each stroke
    # draws itself in on load with a CSS animation; reduced motion shows it
    # drawn. With in_view: true a controller holds the mark until the text
    # scrolls into view, once.
    #
    # Adapted from Magic UI's highlighter (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. The original measures the
    # text and draws with rough-notation on the client. Here the same pen
    # (rough-notation's layout of each mark, and the line, ellipse and
    # seeded random it draws them with) runs on the server over a box sized
    # from the phrase at about 16px, which the SVG then stretches to the
    # real one: each pass wanders on its own, as the original's do, and the
    # sketch is the same on every render.
    #
    # @example A sentence with two marks
    #   The <%= magicui_highlighter(action: :underline, color: "#FF9800") { "Magic UI Highlighter" } %>
    #   makes <%= magicui_highlighter(color: "#87CEFA") { "text stand out" } %>.
    class Component < Poetry::Core::Component
      helper :magicui_highlighter

      ACTIONS = %i[highlight underline box circle strike_through crossed_off bracket].freeze
      # A CSS colour that is safe in a style attribute: a hex, a name, or a
      # function such as var(), oklch() or color-mix().
      COLOR = /\A[#a-zA-Z0-9\s(),.%\/-]+\z/

      # The pen as rough-notation sets it: how far a point may wander, how
      # rough a line is (twice as rough for a highlight), how closely an
      # ellipse keeps its radius, and its fewest steps.
      MAX_OFFSET = 2
      ROUGHNESS = 1.5
      HIGHLIGHT_ROUGHNESS = 3
      CURVE_FITTING = 0.95
      CURVE_STEPS = 9
      # The text box the pen works on, in px: the phrase at 16px, each
      # character about 0.45em wide, on a 1.625 line. The SVG stretches it
      # to the real box, so the sketch keeps its shape at any size.
      EM = 16.0
      CHAR_WIDTH = 0.45
      LINE_HEIGHT = 1.625

      AGENT_RULES = [
        "Wrap a few words, inline in a sentence: the mark is one box over them, so keep it to a short phrase.",
        "color: takes any CSS colour; the default is the theme's chart-1. A highlight sits behind the text, so pick a " \
        "colour the text reads on."
      ].freeze

      use_stimulus do
        on :root do
          controller(:"community--magicui-highlighter", if: :in_view) do
            register
          end
        end
      end

      option :action, :symbol, default: :highlight,
                               doc: "The mark: highlight, underline, box, circle, strike_through, crossed_off or bracket."
      option :color, :string, default: "var(--chart-1)", doc: "The mark's colour, any CSS colour."
      option :stroke_width, :float, default: 1.5, doc: "The pen's width in pixels (a highlight fills the text's height)."
      option :animation_duration, :integer, default: 600, doc: "How long the mark takes to draw, in milliseconds."
      option :iterations, :integer, default: 2,
                                    doc: "How many times the pen goes over the mark, 1 to 4 (a bracket is drawn once, as in the original)."
      option :padding, :float, default: 2.0, doc: "Room between the text and the mark, in pixels."
      option :in_view, :boolean, default: false, doc: "Waits to draw until the text scrolls into view, once."

      validates :action, inclusion: { in: ACTIONS }
      validates :color, format: { with: COLOR }
      validates :iterations, inclusion: { in: 1..4 }
      validates :animation_duration, numericality: { greater_than_or_equal_to: 0 }
      validates :stroke_width, :padding, numericality: { greater_than_or_equal_to: 0 }

      part "magicui-highlighter", "The inline-block wrapper around the text",
           states: { "data-action" => { condition: "always - the mark drawn" },
                     "data-hidden" => "in_view only, while the controller holds a mark that has not come into view" },
           vars: { "--magicui-highlighter-color" => "the mark's colour" }
      part "magicui-highlighter-mark", "The SVG stretched over the text and twice the padding round it " \
                                       "(behind the text for a highlight)"
      part "magicui-highlighter-stroke", "One stroke of the pen",
           vars: { "--magicui-highlighter-duration" => "how long this stroke draws",
                   "--magicui-highlighter-delay" => "when this stroke starts" }

      # The root, naming the mark and carrying its colour.
      def root_attributes
        attributes = super("data-action" => action.to_s.dasherize)
        attributes["style"] = [ "--magicui-highlighter-color: #{color}", attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      # roughjs's seeded random (Park and Miller's minimal standard, with
      # JavaScript's 32-bit multiply) and the offsets it draws from it.
      class Pen
        attr_reader :roughness

        def initialize(seed, roughness)
          @seed = seed
          @roughness = roughness
        end

        def random
          @seed = imul(48_271, @seed)
          (@seed & 0x7fffffff).to_f / (2**31)
        end

        # A value between min and max, scaled by the roughness and a gain.
        def offset(min, max, gain = 1) = roughness * gain * ((random * (max - min)) + min)

        def offset_opt(value, gain = 1) = offset(-value, value, gain)

        private

        def imul(left, right)
          product = (left * right) & 0xffffffff
          product >= 2**31 ? product - (2**32) : product
        end
      end

      private

      def mark_attributes
        element_attributes(:mark, { "viewBox" => "0 0 #{number(field_width)} #{number(field_height)}",
                                    "preserveAspectRatio" => "none", "fill" => "none", "aria-hidden" => "true",
                                    "focusable" => "false", "style" => mark_position,
                                    "class" => css(highlight? ? :behind : :over) })
      end

      # One path per stroke, each drawing in after the one before for its
      # share of the duration by length, as rough-notation times them.
      def strokes
        paths = subpaths
        lengths = paths.map { length_of(_1) }
        total = lengths.sum
        elapsed = 0.0
        paths.each_with_index.map do |subpath, index|
          duration = total.positive? ? animation_duration * lengths[index] / total : 0
          delay = elapsed
          elapsed += duration
          element_attributes(:stroke, { "d" => d(subpath), "pathLength" => "1",
                                        "stroke-width" => number(highlight? ? text_height * 0.95 : stroke_width),
                                        "vector-effect" => (highlight? ? nil : "non-scaling-stroke"),
                                        "style" => "--magicui-highlighter-duration: #{number(duration)}ms; " \
                                                   "--magicui-highlighter-delay: #{number(delay)}ms" }.compact)
        end
      end

      def highlight? = action == :highlight

      # The words, for the box the pen works on and the sketch's seed.
      def text = @text ||= CGI.unescapeHTML(content.to_s.gsub(/<[^>]*>/, "")).squish

      def text_width = [ text.length, 1 ].max * CHAR_WIDTH * EM

      def text_height = LINE_HEIGHT * EM

      # The pen's field: the text with twice the padding round it, room for
      # the bracket, which reaches that far past the text.
      def margin = padding * 2

      def field_width = text_width + (margin * 2)

      def field_height = text_height + (margin * 2)

      def mark_position
        reach = "#{number(margin)}px"
        span = "calc(100% + #{number(margin * 2)}px)"
        "top: -#{reach}; left: -#{reach}; width: #{span}; height: #{span}"
      end

      def seed
        value = Zlib.crc32("#{action}:#{text}") & 0x7fffffff
        value.zero? ? 1 : value
      end

      # Each stroke the pen makes, in the field's px, laid out as
      # rough-notation's renderAnnotation lays out its marks: the text's box
      # is (x, y, w, h), and rough-notation pads only the box and circle.
      def subpaths
        x = margin
        y = margin
        w = text_width
        h = text_height
        pen = Pen.new(seed, highlight? ? HIGHLIGHT_ROUGHNESS : ROUGHNESS)
        case action
        when :underline then back_and_forth(pen, x, y + h + padding, x + w)
        when :strike_through, :highlight then back_and_forth(pen, x, y + (h / 2), x + w)
        when :box then box(pen, x - padding, y - padding, w + (padding * 2), h + (padding * 2))
        when :crossed_off
          Array.new(iterations) { _1.odd? ? rough_line(pen, x + w, y + h, x, y) : rough_line(pen, x, y, x + w, y + h) } +
            Array.new(iterations) { _1.odd? ? rough_line(pen, x, y + h, x + w, y) : rough_line(pen, x + w, y, x, y + h) }
        when :bracket
          right = x + w + margin
          corners = [ [ x + w, y - margin ], [ right, y - margin ], [ right, y + h + margin ], [ x + w, y + h + margin ] ]
          corners.each_cons(2).map { |from, to| rough_line(pen, *from, *to) }
        when :circle then circle(x - padding, y - padding, w + (padding * 2), h + (padding * 2))
        end
      end

      # A line drawn once per iteration, every other pass coming back.
      def back_and_forth(pen, x1, y, x2)
        Array.new(iterations) { _1.odd? ? rough_line(pen, x2, y, x1, y) : rough_line(pen, x1, y, x2, y) }
      end

      # A rectangle per iteration: four lines, each its own stroke.
      def box(pen, x, y, width, height)
        corners = [ [ x, y ], [ x + width, y ], [ x + width, y + height ], [ x, y + height ] ]
        Array.new(iterations) { corners.each_index.map { rough_line(pen, *corners[_1], *corners[(_1 + 1) % 4]) } }.flatten(1)
      end

      # rough-notation's circle: every two iterations one doubled ellipse,
      # an odd one a single ellipse, each pen starting from the seed.
      def circle(x, y, width, height)
        cx = x + (width / 2)
        cy = y + (height / 2)
        doubled = Pen.new(seed, ROUGHNESS)
        single = Pen.new(seed, ROUGHNESS)
        full = iterations / 2
        (Array.new(full) { rough_ellipse(doubled, cx, cy, width, height, true) } +
          Array.new(iterations - (full * 2)) { rough_ellipse(single, cx, cy, width, height, false) }).flatten(1)
      end

      # roughjs's line: both ends wander, and the curve between bows to one
      # side and diverges a little, less on a long line.
      def rough_line(pen, x1, y1, x2, y2)
        length_sq = ((x1 - x2)**2) + ((y1 - y2)**2)
        length = Math.sqrt(length_sq)
        gain = if length < 200 then 1
        elsif length > 500 then 0.4
        else (-0.0016668 * length) + 1.233334
        end
        offset = MAX_OFFSET.to_f
        offset = length / 10 if offset * offset * 100 > length_sq
        diverge = 0.2 + (0.2 * pen.random)
        bow_x = pen.offset_opt(MAX_OFFSET * (y2 - y1) / 200.0, gain)
        bow_y = pen.offset_opt(MAX_OFFSET * (x1 - x2) / 200.0, gain)
        wander = -> { pen.offset_opt(offset, gain) }
        start = [ x1 + wander.call, y1 + wander.call ]
        curve = [ bow_x + x1 + ((x2 - x1) * diverge) + wander.call, bow_y + y1 + ((y2 - y1) * diverge) + wander.call,
                  bow_x + x1 + (2 * (x2 - x1) * diverge) + wander.call, bow_y + y1 + (2 * (y2 - y1) * diverge) + wander.call,
                  x2 + wander.call, y2 + wander.call ]
        { start:, curves: [ curve ] }
      end

      # roughjs's ellipse: radii off by up to a few percent, a ring of
      # wandering points from a random start that overshoots it, and a
      # second, looser ring when doubled.
      def rough_ellipse(pen, cx, cy, width, height, doubled)
        perimeter = Math.sqrt(2 * Math::PI * Math.sqrt((((width / 2)**2) + ((height / 2)**2)) / 2))
        increment = 2 * Math::PI / [ CURVE_STEPS, CURVE_STEPS / Math.sqrt(200) * perimeter ].max
        rx = (width / 2).abs
        ry = (height / 2).abs
        rx += pen.offset_opt(rx * (1 - CURVE_FITTING))
        ry += pen.offset_opt(ry * (1 - CURVE_FITTING))
        overlap = increment * pen.offset(0.1, pen.offset(0.4, 1))
        rings = [ through(ring_points(pen, increment, cx, cy, rx, ry, 1, overlap)) ]
        rings << through(ring_points(pen, increment, cx, cy, rx, ry, 1.5, 0)) if doubled
        rings
      end

      def ring_points(pen, increment, cx, cy, rx, ry, wander, overlap)
        start = pen.offset_opt(0.5) - (Math::PI / 2)
        at = lambda do |angle, reach = 1|
          [ pen.offset_opt(wander) + cx + (reach * rx * Math.cos(angle)), pen.offset_opt(wander) + cy + (reach * ry * Math.sin(angle)) ]
        end
        points = [ at.call(start - increment, 0.9) ]
        angle = start
        while angle < (2 * Math::PI) + start - 0.01
          points << at.call(angle)
          angle += increment
        end
        points << at.call(start + (2 * Math::PI) + (overlap * 0.5))
        points << at.call(start + overlap, 0.98)
        points << at.call(start + (overlap * 0.5), 0.9)
      end

      # A Catmull-Rom curve through the points from the second, as cubic
      # Beziers, as roughjs joins them.
      def through(points)
        curves = (1...(points.size - 2)).map do |index|
          before, from, to, after = points.values_at(index - 1, index, index + 1, index + 2)
          [ from[0] + ((to[0] - before[0]) / 6), from[1] + ((to[1] - before[1]) / 6),
            to[0] + ((from[0] - after[0]) / 6), to[1] + ((from[1] - after[1]) / 6), to[0], to[1] ]
        end
        { start: points[1], curves: }
      end

      def d(subpath)
        curves = subpath[:curves].map { |c| "C#{pair(c[0], c[1])} #{pair(c[2], c[3])} #{pair(c[4], c[5])}" }
        "M#{pair(*subpath[:start])} #{curves.join(' ')}"
      end

      # A stroke's length in the field's px, each curve sampled at 16 steps.
      def length_of(subpath)
        from = subpath[:start]
        subpath[:curves].sum do |c|
          points = [ from, [ c[0], c[1] ], [ c[2], c[3] ], [ c[4], c[5] ] ]
          from = points.last
          samples = (0..16).map { bezier(points, _1 / 16.0) }
          samples.each_cons(2).sum { |a, b| Math.hypot(b[0] - a[0], b[1] - a[1]) }
        end
      end

      def bezier(points, t)
        u = 1 - t
        weights = [ u**3, 3 * u * u * t, 3 * u * t * t, t**3 ]
        [ 0, 1 ].map { |axis| points.each_with_index.sum { |point, i| weights[i] * point[axis] } }
      end

      def pair(x, y) = "#{number(x)},#{number(y)}"
      def number(value) = format("%g", value.to_f.round(2) + 0.0)
    end
  end
end
