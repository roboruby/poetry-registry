# frozen_string_literal: true

module Community
  module CultUiSvgShapes
    # One of 26 wide line-art shapes for backgrounds and hero decorations,
    # drawn as an SVG that fills its container's width: polygons and curves,
    # rounded and architectural panels, sacred geometry, and the five
    # Platonic solids as wire projections. Each shape keeps the original's
    # viewBox (2400 units wide), title and numbers; the computed ones (the
    # squircle, the seed and flower of life, Metatron's cube, the Sri
    # Yantra, the wire projections, the golden spiral and the torus) are
    # worked out in Ruby the way the original works them out. Strokes are
    # currentColor at stroke-2 in viewBox units, so a small shape draws a
    # hairline. Closed shapes take the foreground colour; line art takes the
    # colour around it. flip: mirrors the shape about its centre.
    #
    # Adapted from cult-ui's svg-shapes (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A shape across its container
    #   <%= cult_ui_svg_shapes(shape: :flower_of_life) %>
    #
    # @example Mirrored, in the primary colour
    #   <%= cult_ui_svg_shapes(shape: :pennant, flip: :horizontal, class: "text-primary") %>
    #
    # @example Held to a height in a tile
    #   <div class="flex min-h-20 items-center justify-center">
    #     <%= cult_ui_svg_shapes(shape: :gothic_arch_panel, class: "max-h-20") %>
    #   </div>
    class Component < Poetry::Core::Component
      helper :cult_ui_svg_shapes

      FLIPS = %i[none vertical horizontal both].freeze

      AGENT_RULES = [
        "shape: names one of 26 shapes: triangle, circle, ellipse, semicircle, right_triangle, kite, pennant, " \
        "rounded_square, rounded_triangle, squircle, gothic_arch_panel, quarter_circle, single_bracket, " \
        "arrow_pentagon, vesica_piscis, seed_of_life, flower_of_life, metatrons_cube, sri_yantra, " \
        "tetrahedron_wireshape, cube_wireshape, octahedron_wireshape, icosahedron_wireshape, " \
        "dodecahedron_wireshape, golden_spiral, torus_tube.",
        "The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class " \
        "holds it to a height, centred.",
        "The stroke is stroke-2 in viewBox units (2400 wide), a hairline at small sizes: pass a stroke-[Npx] " \
        "class for a heavier line, a text colour class to recolour it."
      ].freeze

      style :shape, default: :triangle, variants: Shapes::TABLE.keys,
                    doc: "Which shape to draw, the original's export in snake_case (:triangle ... :torus_tube)."
      style :flip, default: :none, variants: FLIPS,
                   doc: "none, vertical, horizontal or both: mirrors the shape about its centre."

      part "cult-ui-svg-shapes", "The SVG, titled with the shape's name"

      private

      def entry = Shapes::TABLE.fetch(shape.to_sym)

      def drawing = Shapes.drawing(shape.to_sym)

      def svg_attributes
        root_attributes(fill: "none", viewBox: entry[:view_box], xmlns: "http://www.w3.org/2000/svg", role: "img")
      end
    end
  end
end
