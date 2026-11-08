# frozen_string_literal: true

module Community
  module MagicuiHexagonPattern
    # A honeycomb of hexagon outlines tiled by an SVG pattern, with optional
    # filled cells on top. Meant as a background: it is absolutely positioned
    # to fill the nearest positioned ancestor. The geometry is computed on the
    # server, so the markup is the finished pattern.
    #
    # Adapted from Magic UI's hexagon-pattern (MIT, Copyright (c) Magic UI),
    # https://github.com/magicuidesign/magicui. Tailwind colours became theme
    # tokens, so the default tint follows the theme.
    #
    # @example A dashed honeycomb with two filled cells
    #   <%= magicui_hexagon_pattern(radius: 30, stroke_dasharray: "4 2", hexagons: [[1, 1], [2, 2]]) %>
    class Component < Poetry::Core::Component
      helper :magicui_hexagon_pattern

      SQRT3 = Math.sqrt(3)

      AGENT_RULES = [
        "Put it inside a relatively positioned box; it fills the box and ignores the pointer.",
        "Colour it with fill and stroke classes through class:; hexagons: are [column, row] pairs."
      ].freeze

      option :radius, :float, default: 40.0, doc: "A hexagon's radius, centre to vertex, in pixels."
      option :gap, :float, default: 0.0, doc: "The space between neighbouring hexagons, in pixels."
      option :x, :float, default: -1.0, doc: "The pattern origin's x offset."
      option :y, :float, default: -1.0, doc: "The pattern origin's y offset."
      option :direction, :string, default: "horizontal", doc: "horizontal (flat top) or vertical (pointy top)."
      option :stroke_dasharray, :string, default: "0", doc: "The outlines' SVG stroke-dasharray."
      option :hexagons, ActiveModel::Type::Value.new, default: [].freeze, doc: "[column, row] pairs of cells to fill."

      validates :direction, inclusion: { in: %w[horizontal vertical] }

      part "magicui-hexagon-pattern", "The SVG covering its box"

      private

      def horizontal? = direction == "horizontal"

      def pattern_id = @pattern_id ||= poetry_instance_id("magicui-hexagon-pattern")

      def solid? = [ "", "none", "0" ].include?(stroke_dasharray.to_s.strip)

      def spacing
        @spacing ||= if horizontal?
          col = (3 * radius / 2) + (SQRT3 * gap / 2)
          row = (SQRT3 * radius) + gap
          { col:, row:, w: col * 2, h: row }
        else
          col = (SQRT3 * radius) + gap
          row = (3 * radius / 2) + (SQRT3 * gap / 2)
          { col:, row:, w: col, h: row * 2 }
        end
      end

      def tile_w = spacing[:w]

      def tile_h = spacing[:h]

      # Centres of the hexagons that touch the tile, with wrapped copies for
      # those crossing an edge.
      def centers
        @centers ||= begin
          col = spacing[:col]
          row = spacing[:row]
          canonical = horizontal? ? [ [ col / 2, row / 2 ], [ col * 3 / 2, row ] ] : [ [ col / 2, row / 2 ], [ col, row * 3 / 2 ] ]
          canonical.flat_map do |cx, cy|
            list = [ [ cx, cy ] ]
            top = cy - radius < 0
            bottom = cy + radius > tile_h
            left = cx - radius < 0
            right = cx + radius > tile_w
            list << [ cx, cy + tile_h ] if top
            list << [ cx, cy - tile_h ] if bottom
            list << [ cx + tile_w, cy ] if left
            list << [ cx - tile_w, cy ] if right
            list << [ cx + tile_w, cy + tile_h ] if top && left
            list << [ cx - tile_w, cy + tile_h ] if top && right
            list << [ cx + tile_w, cy - tile_h ] if bottom && left
            list << [ cx - tile_w, cy - tile_h ] if bottom && right
            list
          end
        end
      end

      def vertices(cx, cy, r)
        start = horizontal? ? 0 : 30
        (0...6).map do |i|
          angle = (start + (i * 60)) * Math::PI / 180
          [ cx + (r * Math.cos(angle)), cy + (r * Math.sin(angle)) ]
        end
      end

      def points(cx, cy, r) = vertices(cx, cy, r).map { |px, py| "#{num(px)},#{num(py)}" }.join(" ")

      # Each shared edge once, so a dashed line is not drawn twice over itself.
      def edges
        seen = {}
        centers.each do |cx, cy|
          verts = vertices(cx, cy, radius)
          6.times do |i|
            a = verts[i]
            b = verts[(i + 1) % 6]
            a, b = b, a unless a[0] < b[0] || (a[0] == b[0] && a[1] <= b[1])
            seen[[ a.map { it.round(6) }, b.map { it.round(6) } ]] ||= [ a, b ]
          end
        end
        seen.values
      end

      def hex_center(col, row)
        c = spacing[:col]
        r = spacing[:row]
        if horizontal?
          [ (col * c) + (c / 2), (row * r) + (r / 2) + (col.odd? ? r / 2 : 0) ]
        else
          [ (col * c) + (c / 2) + (row.odd? ? c / 2 : 0), (row * r) + (r / 2) ]
        end
      end

      def cells = Array(hexagons).map { |col, row| points(*hex_center(col.to_i, row.to_i), radius - 1) }

      # JavaScript-style number text: no trailing .0, no float noise.
      def num(value)
        rounded = value.to_f.round(6)
        rounded == rounded.to_i ? rounded.to_i.to_s : rounded.to_s
      end

      def x_value = num(x)

      def y_value = num(y)
    end
  end
end
