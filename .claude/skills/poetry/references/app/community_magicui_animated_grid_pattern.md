# community_magicui_animated_grid_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_grid_pattern (`magicui_animated_grid_pattern`)

Class: Community::MagicuiAnimatedGridPattern::Component - BEM block `community-magicui_animated_grid_pattern`.
- `duration:` (float) - default 4 - Seconds a square takes to fade in, and again to fade out.
- `height:` (float) - default 40 - A grid cell's height, in pixels.
- `max_opacity:` (float) - default 0.5 - How far a square fades in, from 0 to 1.
- `num_squares:` (integer) - default 50 - How many squares light up.
- `repeat_delay:` (float) - default 0.5 - Seconds a square stays lit between its fades.
- `stroke_dasharray:` (float) - default 0 - The dash and gap length of the grid lines; 0 draws them solid.
- `width:` (float) - default 40 - A grid cell's width, in pixels.
- `x:` (float) - default -1 - The grid's horizontal offset, in pixels.
- `y:` (float) - default -1 - The grid's vertical offset, in pixels.
- PART `magicui-animated-grid-pattern` - The aria-hidden svg filling its positioned parent: the grid and the squares
- PART `magicui-animated-grid-pattern-squares` - The layer the squares sit in, offset with the grid | vars: --magicui-animated-grid-pattern-duration (one fade's length); --magicui-animated-grid-pattern-repeat-delay (how long a square stays lit); --magicui-animated-grid-pattern-max-opacity (a lit square's opacity)
- PART `magicui-animated-grid-pattern-square` - One square: it fades in, stays lit, fades out and moves | vars: --magicui-animated-grid-pattern-delay (its start, a tenth of a second after the square before)
- WIRING root: `community--magicui-animated-grid-pattern` registers; values width, height
- WIRING square: `community--magicui-animated-grid-pattern` targets square
- RULE: Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.
- RULE: Shape it with class: (a mask-image fade, a skew, inset and height); the lines take stroke-* and the squares take the text color.
