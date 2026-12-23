# community_magicui_interactive_grid_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_interactive_grid_pattern (`magicui_interactive_grid_pattern`)

Class: Community::MagicuiInteractiveGridPattern::Component - BEM block `community-magicui_interactive_grid_pattern`.
- `height:` (integer) - default 40 - Height of each square in pixels.
- `squares:` (any) - default [24, 24] - [columns, rows] of squares.
- `squares_class:` (string) - Extra classes for every square.
- `width:` (integer) - default 40 - Width of each square in pixels.
- PART `magicui-interactive-grid-pattern` - The SVG root
- PART `magicui-interactive-grid-pattern-square` - One grid square
- RULE: The pattern is absolutely positioned: put it in a relative, overflow-hidden parent and place content above it.
- RULE: squares: is [columns, rows]; every square is a rect, so keep the count modest.
