# frozen_string_literal: true

module Community
  module CultUiSvgShapesAnimated
    # One of 39 wide SVG shapes for backgrounds and hero decorations that
    # draws its outline when it scrolls into view: polygons and curves,
    # rounded and architectural panels, sacred geometry, and the five
    # Platonic solids as wire projections. Each shape keeps the original's
    # viewBox (2400 units wide), title and numbers; the computed ones (the
    # squircle, the seed and flower of life, Metatron's cube, the Sri
    # Yantra, the wire projections, the golden spiral and the torus) are
    # worked out in Ruby the way the original works them out. Strokes are
    # currentColor at stroke-2 in viewBox units, so a small shape draws a
    # hairline; the colour is the foreground at 70%. flip: mirrors the
    # shape about its centre.
    #
    # The SVG renders drawn, with no JavaScript. A Stimulus controller
    # arms it (every outline undrawn) when it connects and motion is
    # allowed, then draws it once, when a quarter of it is on screen: each
    # element's dash grows over 0.72 s (the golden spiral's, Metatron's and
    # the torus's elements have their own durations) on the original's ease,
    # 9 ms after the one before it. One IntersectionObserver watches the
    # whole SVG where the original watches each element. Under reduced
    # motion the shape stays drawn. A button anywhere on the page with
    # data-cult-ui-svg-shapes-animated-replay arms every shape on the page
    # again; one out of view draws when it next comes into view.
    #
    # Adapted from cult-ui's svg-shapes-animated (MIT, Copyright (c) 2023
    # Jordan-Gilliam), https://github.com/nolly-studio/cult-ui.
    #
    # @example A shape across its container
    #   <%= cult_ui_svg_shapes_animated(shape: :flower_of_life) %>
    #
    # @example Mirrored, in the primary colour
    #   <%= cult_ui_svg_shapes_animated(shape: :pennant, flip: :horizontal, class: "text-primary") %>
    #
    # @example Held to a height in a tile, with a button that draws it again
    #   <div class="flex min-h-20 items-center justify-center">
    #     <%= cult_ui_svg_shapes_animated(shape: :gothic_arch_panel, class: "max-h-20") %>
    #   </div>
    #   <%= poetry_button(variant: :outline, size: :sm, "data-cult-ui-svg-shapes-animated-replay": "") { "Replay" } %>
    class Component < Poetry::Core::Component
      helper :cult_ui_svg_shapes_animated

      FLIPS = %i[none vertical horizontal both].freeze

      AGENT_RULES = [
        "shape: names one of 39 shapes: triangle, circle, ellipse, semicircle, right_triangle, kite, pennant, " \
        "rounded_square, rounded_triangle, squircle, gothic_arch_panel, quarter_circle, arrow_pentagon, diamond, " \
        "trapezoid, octagon, parallelogram, ribbon_banner, hourglass_bowtie_panel, scalloped_top_panel, " \
        "rounded_rect_corner_bite, double_notch_tech, ogee_onion_dome_panel, chevron, cross, pill, " \
        "inverted_arch_panel, vesica_piscis, seed_of_life, flower_of_life, metatrons_cube, sri_yantra, " \
        "tetrahedron_wireframe, cube_wireframe, octahedron_wireframe, icosahedron_wireframe, " \
        "dodecahedron_wireframe, golden_spiral, torus_tube.",
        "The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class " \
        "holds it to a height, centred.",
        "The stroke is stroke-2 in viewBox units (2400 wide), a hairline at small sizes: pass a stroke-[Npx] " \
        "class for a heavier line, a text colour class to recolour it.",
        "The shape draws itself once when it scrolls into view. A button with " \
        "data-cult-ui-svg-shapes-animated-replay (any element, no id) makes every shape on the page draw again."
      ].freeze

      use_stimulus do
        on :root do
          controller :"community--cult-ui-svg-shapes-animated" do
            register
          end
        end
      end

      style :shape, default: :triangle, variants: Shapes::TABLE.keys,
                    doc: "Which shape to draw, the original's export in snake_case (:triangle ... :torus_tube)."
      style :flip, default: :none, variants: FLIPS,
                   doc: "none, vertical, horizontal or both: mirrors the shape about its centre."

      part "cult-ui-svg-shapes-animated", "The SVG, titled with the shape's name; data-draw reads armed, drawn or still"

      private

      def entry = Shapes::TABLE.fetch(shape.to_sym)

      def drawing = Shapes.drawing(shape.to_sym)

      def svg_attributes
        root_attributes(fill: "none", viewBox: entry[:view_box], xmlns: "http://www.w3.org/2000/svg", role: "img")
      end

      # An element's own attributes with what the draw needs: a path length
      # of 1 so a dash is a share of the outline, its place in the order
      # and, when it is not the usual 0.72 s, its duration. The centre dot
      # of the Sri Yantra fades instead.
      def element_attributes_for(attributes, timing)
        draw = { "data-draw-el" => (timing[:fade] ? "fade" : "stroke"), "data-index" => timing[:index].to_s }
        draw["pathLength"] = "1" unless timing[:fade]
        draw["data-duration"] = timing[:duration].to_s unless timing[:duration] == Shapes::DRAW_SECONDS || timing[:fade]
        attributes.merge(draw)
      end
    end
  end
end
