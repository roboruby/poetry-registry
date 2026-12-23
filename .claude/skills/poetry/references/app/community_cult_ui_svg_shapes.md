# community_cult_ui_svg_shapes - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_svg_shapes (`cult_ui_svg_shapes`)

Class: Community::CultUiSvgShapes::Component - BEM block `community-cult_ui_svg_shapes`.
- `flip:` (symbol) - one of none|vertical|horizontal|both, default "none" - none, vertical, horizontal or both: mirrors the shape about its centre.
- `shape:` (symbol) - one of triangle|circle|ellipse|semicircle|right_triangle|kite|pennant|rounded_square|rounded_triangle|squircle|gothic_arch_panel|quarter_circle|single_bracket|arrow_pentagon|vesica_piscis|seed_of_life|flower_of_life|metatrons_cube|sri_yantra|tetrahedron_wireshape|cube_wireshape|octahedron_wireshape|icosahedron_wireshape|dodecahedron_wireshape|golden_spiral|torus_tube, default "triangle" - Which shape to draw, the original's export in snake_case (:triangle ... :torus_tube).
- PART `cult-ui-svg-shapes` - The SVG, titled with the shape's name
- RULE: shape: names one of 26 shapes: triangle, circle, ellipse, semicircle, right_triangle, kite, pennant, rounded_square, rounded_triangle, squircle, gothic_arch_panel, quarter_circle, single_bracket, arrow_pentagon, vesica_piscis, seed_of_life, flower_of_life, metatrons_cube, sri_yantra, tetrahedron_wireshape, cube_wireshape, octahedron_wireshape, icosahedron_wireshape, dodecahedron_wireshape, golden_spiral, torus_tube.
- RULE: The SVG is w-full: its container sets the width and the viewBox sets the height. A max-h-* class holds it to a height, centred.
- RULE: The stroke is stroke-2 in viewBox units (2400 wide), a hairline at small sizes: pass a stroke-[Npx] class for a heavier line, a text colour class to recolour it.
