# frozen_string_literal: true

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
    # text and draws with rough-notation on the client; here the rough
    # strokes are seeded on the server, so they render the same each time.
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
      # How far a rough point wanders, in the stretched 100-unit box: little
      # along the text, more across it (the box is far wider than tall).
      WANDER_X = 1.2
      WANDER_Y = 5.0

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
      option :iterations, :integer, default: 2, doc: "How many times the pen goes over the mark, 1 to 4."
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
      part "magicui-highlighter-mark", "The SVG stretched over the text (behind it for a highlight)"
      part "magicui-highlighter-stroke", "One pass of the pen",
           vars: { "--magicui-highlighter-duration" => "how long this pass draws",
                   "--magicui-highlighter-delay" => "when this pass starts" }

      # The root, naming the mark and carrying its colour.
      def root_attributes
        attributes = super("data-action" => action.to_s.dasherize)
        attributes["style"] = [ "--magicui-highlighter-color: #{color}", attributes["style"] ].compact_blank.join("; ")
        attributes
      end

      private

      def mark_attributes
        element_attributes(:mark, { "viewBox" => "0 0 #{box_width} 100", "preserveAspectRatio" => "none",
                                    "fill" => "none", "aria-hidden" => "true", "focusable" => "false",
                                    "style" => mark_position, "class" => css(highlight? ? :behind : :over) })
      end

      # One path per pass, each drawing in after the one before.
      def strokes
        pass = animation_duration.to_f / iterations
        Array.new(iterations) do |index|
          element_attributes(:stroke, { "d" => path(index), "pathLength" => "1", "stroke-width" => number(highlight? ? 96 : stroke_width),
                                        "vector-effect" => (highlight? ? nil : "non-scaling-stroke"),
                                        "stroke-linecap" => highlight? ? "butt" : "round", "stroke-linejoin" => "round",
                                        "style" => "--magicui-highlighter-duration: #{number(pass)}ms; " \
                                                   "--magicui-highlighter-delay: #{number(pass * index)}ms" }.compact)
        end
      end

      def highlight? = action == :highlight

      # The bracket is a narrow box just past the text's right edge; every
      # other mark covers the text and its padding.
      def box_width = action == :bracket ? 10 : 100

      def mark_position
        pad = "#{number(padding)}px"
        span = "calc(100% + #{number(padding * 2)}px)"
        return "top: -#{pad}; left: 100%; width: calc(#{pad} + 0.25em); height: #{span}" if action == :bracket

        "top: -#{pad}; left: -#{pad}; width: #{span}; height: #{span}"
      end

      # The rough path for one pass, from a seed fixed per mark and pass.
      def path(index)
        random = Random.new(Zlib.crc32("#{action}:#{index}"))
        case action
        when :highlight then line(random, 0, 50, 100, 50, wander_y: 2.5)
        when :underline then line(random, 0, 100, 100, 100)
        when :strike_through then line(random, 0, 50, 100, 50)
        when :crossed_off then line(random, 0, 0, 100, 100) + line(random, 100, 0, 0, 100)
        when :box then [ [ 0, 0, 100, 0 ], [ 100, 0, 100, 100 ], [ 100, 100, 0, 100 ], [ 0, 100, 0, 0 ] ].sum("") { line(random, *_1) }
        when :bracket then line(random, 0, 0, 10, 0, wander_x: 0.4) + line(random, 10, 0, 10, 100, wander_x: 0.4) +
                           line(random, 10, 100, 0, 100, wander_x: 0.4)
        when :circle then ellipse(random)
        end
      end

      # A line that wanders at both ends and bows a little in between.
      def line(random, x1, y1, x2, y2, wander_x: WANDER_X, wander_y: WANDER_Y)
        jitter = ->(value, wander) { value + ((random.rand * 2) - 1) * wander }
        points = [ [ x1, y1 ], [ x1 + ((x2 - x1) / 3.0), y1 + ((y2 - y1) / 3.0) ],
                   [ x1 + ((x2 - x1) * 2 / 3.0), y1 + ((y2 - y1) * 2 / 3.0) ], [ x2, y2 ] ]
        x0, y0, cx1, cy1, cx2, cy2, xe, ye = points.flat_map { |x, y| [ jitter.(x, wander_x), jitter.(y, wander_y) ] }
        "M#{pair(x0, y0)} C#{pair(cx1, cy1)} #{pair(cx2, cy2)} #{pair(xe, ye)}"
      end

      # A loose ellipse a little larger than the text that starts at a
      # random angle and overshoots its start, as a hand-drawn circle does.
      def ellipse(random)
        start = random.rand * Math::PI * 2
        sweep = (Math::PI * 2) + 0.5
        points = Array.new(11) do |step|
          angle = start + (sweep * step / 10)
          scale = 1 + ((random.rand * 2) - 1) * 0.05
          [ 50 + (Math.cos(angle) * 56 * scale), 50 + (Math.sin(angle) * 68 * scale) ]
        end
        smooth(points)
      end

      # A Catmull-Rom curve through the points, as cubic Beziers.
      def smooth(points)
        segments = points.each_cons(2).with_index.map do |(from, to), index|
          before = points[[ index - 1, 0 ].max]
          after = points[[ index + 2, points.size - 1 ].min]
          c1 = [ from[0] + ((to[0] - before[0]) / 6.0), from[1] + ((to[1] - before[1]) / 6.0) ]
          c2 = [ to[0] - ((after[0] - from[0]) / 6.0), to[1] - ((after[1] - from[1]) / 6.0) ]
          "C#{pair(*c1)} #{pair(*c2)} #{pair(*to)}"
        end
        "M#{pair(*points.first)} #{segments.join(' ')}"
      end

      def pair(x, y) = "#{number(x)},#{number(y)}"
      def number(value) = format("%g", value.to_f.round(2) + 0.0)
    end
  end
end
