# community_magicui_glare_hover - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_glare_hover (`magicui_glare_hover`)

Class: Community::MagicuiGlareHover::Component - BEM block `community-magicui_glare_hover`.
- `angle:` (integer) - default -45 - The gradient's angle in degrees.
- `background:` (string) - default "var(--card)" - The wrapper's background, any CSS color.
- `color:` (string) - default "var(--foreground)" - The glare's color, any CSS color.
- `duration:` (integer) - default 650 - How long the sweep takes, in milliseconds.
- `height:` (string) - A CSS height for the root, such as auto or 200px.
- `opacity:` (float) - default 0.5 - The glare's strength, 0 to 1.
- `play_once:` (boolean) - default false - Sweep only on entering; leaving resets at once.
- `size:` (integer) - default 250 - The glare tile's size, as a percentage of the element.
- `width:` (string) - A CSS width for the root, such as 100% or 320px.
- PART `magicui-glare-hover` - The root holding the content and the glare layer
- RULE: color: and background: take any CSS color; the defaults follow the theme. opacity: is 0 to 1.
- RULE: angle: is degrees, size: a percentage of the element, duration: milliseconds. width: and height: take any CSS length.
