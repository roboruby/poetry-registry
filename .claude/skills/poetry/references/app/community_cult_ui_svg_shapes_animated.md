# community_cult_ui_svg_shapes_animated - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_svg_shapes_animated (`cult_ui_svg_shapes_animated`)

Class: Community::CultUiSvgShapesAnimated::Component - BEM block `community-cult_ui_svg_shapes_animated`.
- `flip:` (symbol) - one of none|vertical|horizontal|both, default "none" - none, vertical, horizontal or both: mirrors the shape about its centre.
- `shape:` (symbol) - one of triangle|circle|ellipse|semicircle|right_triangle|kite|pennant|rounded_square|rounded_triangle|squircle|gothic_arch_panel|quarter_circle|arrow_pentagon|diamond|trapezoid|octagon|parallelogram|ribbon_banner|hourglass_bowtie_panel|scalloped_top_panel|rounded_rect_corner_bite|double_notch_tech|ogee_onion_dome_panel|chevron|cross|pill|inverted_arch_panel|vesica_piscis|seed_of_life|flower_of_life|metatrons_cube|sri_yantra|tetrahedron_wireframe|cube_wireframe|octahedron_wireframe|icosahedron_wireframe|dodecahedron_wireframe|golden_spiral|torus_tube, default "triangle" - Which shape to draw, the original's export in snake_case (:triangle ... :torus_tube).
- PART `cult-ui-svg-shapes-animated` - The SVG, titled with the shape's name; data-draw reads armed, drawn or still
- WIRING root: `community--cult-ui-svg-shapes-animated` registers
- RULE: shape: names one of 39 shapes: triangle, circle, ellipse, semicircle, right_triangle, kite, pennant, rounded_square, rounded_triangle, squircle, gothic_arch_panel, quarter_circle, arrow_pentagon, diamond, trapezoid, octagon, parallelogram, ribbon_banner, hourglass_bowtie_panel, scalloped_top_panel, rounded_rect_corner_bite, double_notch_tech, ogee_onion_dome_panel, chevron, cross, pill, inverted_arch_panel, vesica_piscis, seed_of_life, flower_of_life, metatrons_cube, sri_yantra, tetrahedron_wireframe, cube_wireframe, octahedron_wireframe, icosahedron_wireframe, dodecahedron_wireframe, golden_spiral, torus_tube.
- RULE: The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class holds it to a height, centred.
- RULE: The stroke is stroke-2 in viewBox units (2400 wide), a hairline at small sizes: pass a stroke-[Npx] class for a heavier line, a text colour class to recolour it.
- RULE: The shape draws itself once when it scrolls into view. A button with data-cult-ui-svg-shapes-animated-replay (any element, no id) makes every shape on the page draw again.
