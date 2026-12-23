# community_magicui_dot_pattern - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_dot_pattern (`magicui_dot_pattern`)

Class: Community::MagicuiDotPattern::Component - BEM block `community-magicui_dot_pattern`.
- `cr:` (float) - default 1 - A dot's radius, in pixels.
- `cx:` (float) - default 1 - A dot's horizontal offset inside its cell, in pixels.
- `cy:` (float) - default 1 - A dot's vertical offset inside its cell, in pixels.
- `glow:` (boolean) - default false - Whether each dot glows and pulses on its own timing.
- `height:` (float) - default 16 - The vertical spacing between dots, in pixels.
- `width:` (float) - default 16 - The horizontal spacing between dots, in pixels.
- `x:` (float) - default 0 - The pattern's horizontal offset, in pixels.
- `y:` (float) - default 0 - The pattern's vertical offset, in pixels.
- PART `magicui-dot-pattern` - The aria-hidden svg filling its positioned parent
- PART `magicui-dot-pattern-field` - The rect painted with the dot pattern; the glowing dots take its place
- PART `magicui-dot-pattern-dots` - The layer the controller draws the glowing dots in
- PART `magicui-dot-pattern-dot` - One glowing dot, pulsing | vars: --magicui-dot-pattern-delay (its start, random up to 5 seconds); --magicui-dot-pattern-duration (one pulse's length, random 2 to 5 seconds)
- WIRING root: `community--magicui-dot-pattern` registers; values width, height, x, y, cx, cy, cr, glow
- WIRING dots: `community--magicui-dot-pattern` targets dots
- WIRING field: `community--magicui-dot-pattern` targets field
- RULE: Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.
- RULE: Shape it with class: (a mask-image fade, opacity); the dots take the text color.
