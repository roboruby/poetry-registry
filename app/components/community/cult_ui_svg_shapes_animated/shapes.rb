# frozen_string_literal: true

module Community
  module CultUiSvgShapesAnimated
    # The 39 shapes as data. Each entry is the original's title, viewBox,
    # class set (art: :closed or :line), drawing and draw timing. A drawing is
    # a list of [tag, attributes] pairs, or the name of the builder below that
    # computes it the way the original does. Every element strokes in
    # currentColor unless its attributes set stroke:. Numbers print as
    # JavaScript prints them (1300, not 1300.0), so the markup carries the
    # original's values.
    #
    # Each element is drawn at its place in the list: it starts 9 ms times
    # that place after the shape does and takes 0.72 s unless the entry's
    # durations: says otherwise, as runs of [count, seconds] from the first
    # element. fade: :last has the last element, the Sri Yantra's centre
    # dot, fade in over 0.28 s instead of drawing.
    module Shapes
      CX = 1200
      CY = 500
      DRAW_SECONDS = 0.72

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
          draw: [ [ :rect, { fill: "none", height: 898, rx: 80, width: 2398, x: 1, y: 1 } ] ]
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
        arrow_pentagon: {
          title: "Arrow pentagon shape", view_box: "0 0 2400 600", art: :closed,
          draw: [ [ :path, { d: "M1 1H2000L2399 300L2000 599H1Z" } ] ]
        },
        diamond: {
          title: "Diamond rhombus shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1200 2L2398 500L1200 998L2 500Z" } ] ]
        },
        trapezoid: {
          title: "Trapezoid shape wider at base", view_box: "0 0 2400 900", art: :closed,
          draw: [ [ :path, { d: "M1 899H2399L2099 1H301Z" } ] ]
        },
        octagon: {
          title: "Octagonal shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M201 2H2199L2398 201V799L2199 998H201L2 799V201Z" } ] ]
        },
        parallelogram: {
          title: "Parallelogram shape with softened corners", view_box: "0 0 2400 800", art: :closed,
          draw: [ [ :path, { d: "M1 799L195 7C197 4 199 2 203 2H2393C2396 2 2398 4 2399 7L2205 793C2203 796 2201 799 2197 799H7C4 799 2 797 1 793Z" } ] ]
        },
        ribbon_banner: {
          title: "Ribbon banner with softened end notches", view_box: "0 0 2400 400", art: :closed,
          draw: [ [ :path, { d: "M1 1H2399L2294 194C2292 197 2292 200 2292 200C2292 200 2292 203 2294 206L2399 399H1L106 206C108 203 108 200 108 200C108 200 108 197 106 194L1 1Z" } ] ]
        },
        hourglass_bowtie_panel: {
          title: "Hourglass panel with softened waist", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1 1H2399L1606 494C1603 497 1601 500 1603 503L2399 999H1L797 503C800 500 798 497 797 494L1 1Z" } ] ]
        },
        scalloped_top_panel: {
          title: "Rectangular panel with scalloped top edge", view_box: "0 0 2400 900", art: :closed,
          draw: [ [ :path, { d: "M1 899V101A100 100 0 0 1 200 101A100 100 0 0 1 400 101A100 100 0 0 1 600 101A100 100 0 0 1 800 101A100 100 0 0 1 1000 101A100 100 0 0 1 1200 101A100 100 0 0 1 1400 101A100 100 0 0 1 1600 101A100 100 0 0 1 1800 101A100 100 0 0 1 2000 101A100 100 0 0 1 2200 101A100 100 0 0 1 2399 101V899H1Z" } ] ]
        },
        rounded_rect_corner_bite: {
          title: "Rounded rectangle with bottom-right circular bite", view_box: "0 0 2400 900", art: :closed,
          draw: [ [ :path, { d: "M31 1H2369C2386 1 2399 14 2399 31V699A200 200 0 0 0 2199 899H31C14 899 1 886 1 869V31C1 14 14 1 31 1Z" } ] ]
        },
        double_notch_tech: {
          title: "Tech shape with double top notches and side steps", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M6 1H556C558 1 560 2 561 4L596 46C598 49 602 49 604 46L639 4C640 2 642 1 644 1H1756C1758 1 1760 2 1761 4L1796 46C1798 49 1802 49 1804 46L1839 4C1840 2 1842 1 1844 1H2394C2397 1 2399 3 2399 6V244C2399 247 2397 250 2394 250H2366C2363 250 2361 252 2361 255V745C2361 748 2363 750 2366 750H2394C2397 750 2399 752 2399 756V994C2399 997 2397 999 2394 999H6C3 999 1 997 1 994V756C1 752 3 750 6 750H34C37 750 39 748 39 745V255C39 252 37 250 34 250H6C3 250 1 247 1 244V6C1 3 3 1 6 1Z" } ] ]
        },
        ogee_onion_dome_panel: {
          title: "Ogee arch panel with pointed crest", view_box: "0 0 2400 1200", art: :closed,
          draw: [ [ :path, { d: "M1 1199V400C1 280 300 180 600 80C900 -20 1100 2 1200 2C1300 2 1500 -20 1800 80C2100 180 2399 280 2399 400V1199H1Z" } ] ]
        },
        chevron: {
          title: "Chevron arrow shape", view_box: "0 0 2400 600", art: :closed,
          draw: [ [ :path, { d: "M1 1H2100L2399 300L2100 599H1L300 300Z" } ] ]
        },
        cross: {
          title: "Cross plus shape", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M800 2H1600V333H2398V667H1600V998H800V667H2V333H800Z" } ] ]
        },
        pill: {
          title: "Pill or stadium rounded rectangle shape", view_box: "0 0 2400 800", art: :closed,
          draw: [ [ :path, { d: "M400 2H2000A398 398 0 0 1 2000 798H400A398 398 0 0 1 400 2Z" } ] ]
        },
        inverted_arch_panel: {
          title: "Inverted arch panel with concave bottom", view_box: "0 0 2400 1000", art: :closed,
          draw: [ [ :path, { d: "M1 1H2399V700A1200 300 0 0 1 1 700Z" } ] ]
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
          draw: :metatrons_cube,
          durations: [ [ 78, 0.45 ], [ 13, 0.55 ] ]
        },
        sri_yantra: {
          title: "Sri Yantra — nine interlocking triangles", view_box: "0 0 2400 1000", art: :line, draw: :sri_yantra, fade: :last
        },
        tetrahedron_wireframe: {
          title: "Tetrahedron wireframe projection", view_box: "0 0 2400 1000", art: :line, draw: :tetrahedron
        },
        cube_wireframe: {
          title: "Cube wireframe projection", view_box: "0 0 2400 1000", art: :line, draw: :cube
        },
        octahedron_wireframe: {
          title: "Octahedron wireframe projection", view_box: "0 0 2400 1000", art: :line, draw: :octahedron
        },
        icosahedron_wireframe: {
          title: "Icosahedron wireframe projection", view_box: "0 0 2400 1000", art: :line, draw: :icosahedron
        },
        dodecahedron_wireframe: {
          title: "Dodecahedron wireframe projection", view_box: "0 0 2400 1000", art: :line, draw: :dodecahedron
        },
        golden_spiral: {
          title: "Golden spiral within nested golden rectangles", view_box: "0 0 2400 1000", art: :line,
          draw: :golden_spiral,
          durations: [ [ 9, 0.5 ], [ 1, 1.35 ] ]
        },
        torus_tube: {
          title: "Tube torus — overlapping rings", view_box: "0 0 2400 1000", art: :line, draw: :torus_tube, durations: [ [ 2, 0.72 ], [ 24, 0.55 ] ]
        }
      }.each_value(&:freeze).freeze

      module_function

      # The shape's elements, each [tag, attributes, timing]: attributes with
      # their numbers printed and stroke="currentColor" unless the element sets
      # its own stroke, timing { index:, duration:, fade: } for the draw.
      def drawing(name)
        entry = TABLE.fetch(name)
        draw = entry[:draw]
        elements = draw.is_a?(Symbol) ? public_send(draw) : draw
        durations = (entry[:durations] || []).flat_map { |count, seconds| [ seconds ] * count }
        elements.each_with_index.map do |(tag, attributes), index|
          fade = entry[:fade] == :last && index == elements.size - 1
          attributes = { stroke: "currentColor" }.merge(attributes).transform_values { |value| number(value) }
          [ tag, attributes, { index: index, duration: durations[index] || DRAW_SECONDS, fade: fade } ]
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
