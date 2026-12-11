# frozen_string_literal: true

module Community
  module CultUiSvgShapes
    # The 26 shapes as data. Each entry is the original's title, viewBox,
    # class set (art: :closed or :line) and drawing. A drawing is a list of
    # [tag, attributes] pairs, or the name of the builder below that computes
    # it the way the original does. Every element strokes in currentColor
    # unless its attributes set stroke:. Numbers print as JavaScript prints
    # them (1300, not 1300.0), so the markup carries the original's values.
    module Shapes
      CX = 1200
      CY = 500

      TABLE = {
        triangle: {
          title: "Equilateral triangle shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1200 2L2398 998H2Z" } ] ]
        },
        circle: {
          title: "Circular shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :circle, { cx: 1200, cy: 500, r: 498 } ] ]
        },
        ellipse: {
          title: "Horizontal ellipse shape", view_box: "0 0 2400 800", art: :closed,
          draw: [ [ :ellipse, { cx: 1200, cy: 400, rx: 1000, ry: 398 } ] ]
        },
        semicircle: {
          title: "Semicircle D-shape with flat left edge", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1 2H1200A498 498 0 0 1 1200 998H1Z" } ] ]
        },
        right_triangle: {
          title: "Right triangle shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M2 2L2398 998H2Z" } ] ]
        },
        kite: {
          title: "Kite shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1200 2L1700 400L1200 998L700 400Z" } ] ]
        },
        pennant: {
          title: "Pennant flag shape tapering to a point", view_box: "0 0 2400 600", art: :closed,
          draw: [ [ :path, { d: "M1 1H1800L2399 300L1800 599H1Z" } ] ]
        },
        rounded_square: {
          title: "Rounded square shape", view_box: "0 0 2400 900", art: :closed,
          draw: [ [ :rect, { height: 898, rx: 80, width: 2398, x: 1, y: 1 } ] ]
        },
        rounded_triangle: {
          title: "Rounded triangle shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1200 42 C1210 22 1220 12 1240 32 L2340 940 C2360 970 2355 988 2330 988 H70 " \
                                "C45 988 40 970 60 940 L1160 32 C1180 12 1190 22 1200 42Z" } ] ]
        },
        squircle: {
          title: "Squircle superellipse shape", view_box: "0 0 2400 900", art: :closed, draw: :squircle
        },
        gothic_arch_panel: {
          title: "Gothic pointed arch panel", view_box: "0 0 2400 1200", art: :closed,
          draw: [ [ :path, { d: "M1 1199V500 C1 200 600 2 1200 2 C1800 2 2399 200 2399 500 V1199H1Z" } ] ]
        },
        quarter_circle: {
          title: "Quarter circle fan wedge", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M2 998V2A996 996 0 0 1 998 998Z" } ] ]
        },
        single_bracket: {
          title: "Single square bracket shape", view_box: "0 0 2400 900", art: :line,
          draw: [ [ :path, { d: "M500 1H6C3 1 1 3 1 6V894C1 897 3 899 6 899H500" } ] ]
        },
        arrow_pentagon: {
          title: "Arrow pentagon shape", view_box: "0 0 2400 600", art: :closed,
          draw: [ [ :path, { d: "M1 1H2000L2399 300L2000 599H1Z" } ] ]
        },
        vesica_piscis: {
          title: "Vesica Piscis — two overlapping circles", view_box: "0 0 2400 1000", art: :line,
          draw: [ [ :circle, { cx: 1050, cy: 500, r: 300 } ], [ :circle, { cx: 1350, cy: 500, r: 300 } ] ]
        },
        seed_of_life: {
          title: "Seed of Life — seven overlapping circles", view_box: "0 0 2400 1000", art: :line, draw: :seed_of_life
        },
        flower_of_life: {
          title: "Flower of Life — 19 overlapping circles", view_box: "0 0 2400 1000", art: :line, draw: :flower_of_life
        },
        metatrons_cube: {
          title: "Metatron's Cube — 13 circles connected by lines", view_box: "0 0 2400 1000", art: :line,
          draw: :metatrons_cube
        },
        sri_yantra: {
          title: "Sri Yantra — nine interlocking triangles", view_box: "0 0 2400 1000", art: :line, draw: :sri_yantra
        },
        tetrahedron_wireshape: {
          title: "Tetrahedron wireshape projection", view_box: "0 0 2400 1000", art: :line, draw: :tetrahedron
        },
        cube_wireshape: {
          title: "Cube wireshape projection", view_box: "0 0 2400 1000", art: :line, draw: :cube
        },
        octahedron_wireshape: {
          title: "Octahedron wireshape projection", view_box: "0 0 2400 1000", art: :line, draw: :octahedron
        },
        icosahedron_wireshape: {
          title: "Icosahedron wireshape projection", view_box: "0 0 2400 1000", art: :line, draw: :icosahedron
        },
        dodecahedron_wireshape: {
          title: "Dodecahedron wireshape projection", view_box: "0 0 2400 1000", art: :line, draw: :dodecahedron
        },
        golden_spiral: {
          title: "Golden spiral within nested golden rectangles", view_box: "0 0 2400 1000", art: :line,
          draw: :golden_spiral
        },
        torus_tube: {
          title: "Tube torus — overlapping rings", view_box: "0 0 2400 1000", art: :line, draw: :torus_tube
        }
      }.each_value(&:freeze).freeze

      module_function

      # The shape's elements, each [tag, attributes] with its numbers printed
      # and stroke="currentColor" unless the element sets its own stroke.
      def drawing(name)
        draw = TABLE.fetch(name)[:draw]
        elements = draw.is_a?(Symbol) ? public_send(draw) : draw
        elements.map do |tag, attributes|
          [ tag, { stroke: "currentColor" }.merge(attributes).transform_values { |value| number(value) } ]
        end
      end

      # A number as JavaScript writes it into an attribute: a whole float
      # drops its ".0". Every value here lies between 1e-4 and 1e16, where
      # Ruby and JavaScript otherwise print floats alike.
      def number(value)
        return value unless value.is_a?(Numeric)
        return value.to_i.to_s if value.is_a?(Float) && value.finite? && value == value.truncate

        value.to_s
      end

      def point(x, y) = "#{number(x)},#{number(y)}"

      def points(vertices) = vertices.map { |x, y| point(x, y) }.join(" ")

      def circle(cx, cy, r, **extra) = [ :circle, { cx: cx, cy: cy, r: r }.merge(extra) ]

      def line(from, to, **extra) = [ :line, { x1: from[0], x2: to[0], y1: from[1], y2: to[1] }.merge(extra) ]

      def polygon(vertices) = [ :polygon, { fill: "none", points: points(vertices) } ]

      # count points round the centre at radius, step_degrees apart, the
      # first at offset_degrees and the whole ring turned back by start
      # radians (Math::PI / 2 puts the first at the top). The arithmetic is
      # the original's, in its order, so the floats come out the same.
      def ring(count, radius, step_degrees, start = 0, offset_degrees: 0)
        Array.new(count) do |i|
          angle = ((i * step_degrees + offset_degrees) * Math::PI) / 180 - start
          [ CX + radius * Math.cos(angle), CY + radius * Math.sin(angle) ]
        end
      end

      # Four cubic curves round the centre, the control points at 0.85 of
      # the half width and height.
      def squircle
        cx = 1200
        cy = 450
        half = 440
        k = 0.85
        t = cy - half
        b = cy + half
        l = cx - half
        r = cx + half
        kw = half * k
        kh = half * k
        n = ->(value) { number(value) }
        d = "M#{n[cx]} #{n[t]} " \
            "C#{n[cx + kw]} #{n[t]} #{n[r]} #{n[cy - kh]} #{n[r]} #{n[cy]} " \
            "C#{n[r]} #{n[cy + kh]} #{n[cx + kw]} #{n[b]} #{n[cx]} #{n[b]} " \
            "C#{n[cx - kw]} #{n[b]} #{n[l]} #{n[cy + kh]} #{n[l]} #{n[cy]} " \
            "C#{n[l]} #{n[cy - kh]} #{n[cx - kw]} #{n[t]} #{n[cx]} #{n[t]}Z"
        [ [ :path, { d: d } ] ]
      end

      # A centre circle and six around it at 60 degree steps.
      def seed_of_life
        r = 200
        [ circle(CX, CY, r) ] + ring(6, r, 60).map { |x, y| circle(x, y, r) }
      end

      # A bounding circle, then 19 circles: the centre, six at r, six at 2r
      # and six at r times the square root of 3, turned 30 degrees.
      def flower_of_life
        r = 150
        ring2b = ring(6, r * Math.sqrt(3), 60, offset_degrees: 30)
        centres = [ [ CX, CY ] ] + ring(6, r, 60) + ring(6, 2 * r, 60) + ring2b
        [ circle(CX, CY, 2 * r + r * 0.15) ] + centres.map { |x, y| circle(x, y, r) }
      end

      # Thirteen nodes (the centre and two rings of six, the first at the
      # top), every pair joined at half opacity, then the nodes' circles.
      def metatrons_cube
        ring_r = 200
        nodes = [ [ CX, CY ] ] + ring(6, ring_r, 60, Math::PI / 2) + ring(6, 2 * ring_r, 60, Math::PI / 2)
        lines = nodes.combination(2).map { |from, to| line(from, to, "stroke-opacity": 0.5) }
        lines + nodes.map { |x, y| circle(x, y, 60) }
      end

      SRI_YANTRA_UP = [ [ 280, -310, 310 ], [ 220, -240, 250 ], [ 140, -160, 175 ], [ 70, -80, 100 ] ].freeze
      SRI_YANTRA_DOWN = [ [ -280, 310, 310 ], [ -230, 250, 260 ], [ -170, 180, 195 ], [ -110, 110, 135 ],
                          [ -50, 50, 70 ] ].freeze

      # Two rings, four triangles pointing up and five down (base, apex
      # and half width from the centre line), and the centre dot.
      def sri_yantra
        triangles = (SRI_YANTRA_UP + SRI_YANTRA_DOWN).map do |base, apex, half|
          polygon([ [ CX, CY + apex ], [ CX - half, CY + base ], [ CX + half, CY + base ] ])
        end
        [ circle(CX, CY, 340), circle(CX, CY, 355) ] + triangles + [ circle(CX, CY, 4, fill: "currentColor", stroke: "none") ]
      end

      def tetrahedron
        verts = ring(3, 280, 120, Math::PI / 2)
        [ polygon(verts) ] + verts.map { |v| line([ CX, CY ], v) }
      end

      def cube
        outer = ring(4, 260, 90, Math::PI / 4)
        inner = ring(4, 150, 90)
        [ polygon(outer), polygon(inner) ] + outer.each_with_index.map { |v, i| line(v, inner[i]) }
      end

      def octahedron
        r = 280
        equator = ring(4, r, 90)
        top = [ CX, CY - r ]
        bottom = [ CX, CY + r ]
        [ polygon(equator) ] + equator.flat_map { |v| [ line(top, v), line(bottom, v) ] }
      end

      def icosahedron
        outer_r = 280
        outer = ring(5, outer_r, 72, Math::PI / 2)
        inner = ring(5, 130, 72, Math::PI / 2, offset_degrees: 36)
        top = [ CX, CY - outer_r - 20 ]
        bottom = [ CX, CY + outer_r + 20 ]
        pairs = outer.each_with_index.flat_map { |v, i| [ line(v, inner[i]), line(v, inner[(i + 4) % 5]) ] }
        poles = outer.each_with_index.map { |v, i| line(i < 3 ? top : bottom, v) }
        [ polygon(outer), polygon(inner) ] + pairs + poles
      end

      def dodecahedron
        outer = ring(5, 280, 72, Math::PI / 2)
        middle = ring(5, 180, 72, Math::PI / 2, offset_degrees: 36)
        inner = ring(5, 110, 72, Math::PI / 2)
        joins = outer.each_with_index.flat_map do |v, i|
          [ line(v, middle[i]), line(v, middle[(i + 4) % 5]), line(middle[i], inner[i]) ]
        end
        [ polygon(outer), polygon(middle), polygon(inner) ] + joins
      end

      # Nine golden rectangles, each cut from the last by a square, drawn at
      # 0.4 opacity, and the spiral of quarter arcs through the squares.
      def golden_spiral
        phi = (1 + Math.sqrt(5)) / 2
        total_w = 800
        total_h = total_w / phi
        rx = 1200 - total_w / 2
        ry = 500 - total_h / 2
        rw = total_w
        rh = total_h
        rects = []
        arcs = []
        n = ->(value) { number(value) }
        9.times do |i|
          rects << [ :rect, { fill: "none", height: rh, "stroke-opacity": 0.4, width: rw, x: rx, y: ry } ]
          side = [ rw, rh ].min
          case i % 4
          when 0
            arcs << "M#{n[rx + rw]},#{n[ry]} A#{n[side]},#{n[side]} 0 0,1 #{n[rx + rw - side]},#{n[ry + side]}"
            rw -= side
          when 1
            arcs << "M#{n[rx + rw]},#{n[ry + rh]} A#{n[side]},#{n[side]} 0 0,1 #{n[rx]},#{n[ry + rh - side]}"
            rh -= side
          when 2
            arcs << "M#{n[rx]},#{n[ry + rh]} A#{n[side]},#{n[side]} 0 0,1 #{n[rx + side]},#{n[ry]}"
            rx += side
            rw -= side
          else
            arcs << "M#{n[rx]},#{n[ry]} A#{n[side]},#{n[side]} 0 0,1 #{n[rx + rw]},#{n[ry + side]}"
            ry += side
            rh -= side
          end
        end
        rects + [ [ :path, { d: arcs.join(" "), "stroke-width": 1.5 } ] ]
      end

      # The outer edge and the hole at 0.3 opacity, then 24 circles round a
      # foreshortened ring, larger and stronger toward the viewer.
      def torus_tube
        major_r = 280
        tube_r = 100
        ring_count = 24
        tubes = Array.new(ring_count) do |i|
          angle = (i * 360 * Math::PI) / (180 * ring_count)
          scale = 0.6 + 0.4 * Math.sin(angle)
          circle(CX + major_r * Math.cos(angle), CY + major_r * 0.35 * Math.sin(angle), tube_r * scale,
                 "stroke-opacity": 0.3 + 0.7 * scale)
        end
        [
          [ :ellipse, { cx: CX, cy: CY, rx: major_r + tube_r, ry: (major_r + tube_r) * 0.4, "stroke-opacity": 0.3 } ],
          [ :ellipse, { cx: CX, cy: CY, rx: major_r - tube_r, ry: (major_r - tube_r) * 0.4, "stroke-opacity": 0.3 } ]
        ] + tubes
      end
    end
  end
end
