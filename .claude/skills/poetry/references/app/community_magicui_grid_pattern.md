# community_magicui_grid_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_grid_pattern (`magicui_grid_pattern`)

Class: Community::MagicuiGridPattern::Component - BEM block `community-magicui_grid_pattern`.
- `height:` (float) - default 40 - A grid cell's height, in pixels.
- `squares:` (any) - default nil - Cells to fill, as [column, row] pairs.
- `stroke_dasharray:` (string) - default "0" - The dash and gap length of the grid lines; 0 draws them solid.
- `width:` (float) - default 40 - A grid cell's width, in pixels.
- `x:` (float) - default -1 - The grid's horizontal offset, in pixels.
- `y:` (float) - default -1 - The grid's vertical offset, in pixels.
- PART `magicui-grid-pattern` - The aria-hidden svg filling its positioned parent: the grid and the squares
- PART `magicui-grid-pattern-square` - One filled cell
- RULE: Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.
- RULE: Shape it with class: (a mask-image fade, a skew); the lines take stroke-* and the squares take fill-*.
