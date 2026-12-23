# community_magicui_hexagon_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_hexagon_pattern (`magicui_hexagon_pattern`)

Class: Community::MagicuiHexagonPattern::Component - BEM block `community-magicui_hexagon_pattern`.
- `direction:` (string) - one of horizontal|vertical, default "horizontal" - horizontal (flat top) or vertical (pointy top).
- `gap:` (float) - default 0.0 - The space between neighbouring hexagons, in pixels.
- `hexagons:` (any) - default [] - [column, row] pairs of cells to fill.
- `radius:` (float) - default 40.0 - A hexagon's radius, centre to vertex, in pixels.
- `stroke_dasharray:` (string) - default "0" - The outlines' SVG stroke-dasharray.
- `x:` (float) - default -1.0 - The pattern origin's x offset.
- `y:` (float) - default -1.0 - The pattern origin's y offset.
- PART `magicui-hexagon-pattern` - The SVG covering its box
- RULE: Put it inside a relatively positioned box; it fills the box and ignores the pointer.
- RULE: Colour it with fill and stroke classes through class:; hexagons: are [column, row] pairs.
