# community_magicui_animated_beam - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_beam (`magicui_animated_beam`)

Class: Community::MagicuiAnimatedBeam::Component - BEM block `community-magicui_animated_beam`.
- `curvature:` (float) - default 0 - Bends the line: its control point sits this many pixels above the start, below when negative.
- `delay:` (float) - default 0 - Seconds before the first crossing.
- `duration:` (float) - default 5 - Seconds the light takes to cross the container.
- `end_x_offset:` (float) - default 0 - Moves the end right of its element's center, in pixels.
- `end_y_offset:` (float) - default 0 - Moves the end below its element's center, in pixels.
- `from:` (string) - required - The id of the element the beam starts at, inside the same container.
- `gradient_start_color:` (string) - default "var(--chart-1)" - The light's head color, any CSS color.
- `gradient_stop_color:` (string) - default "var(--chart-4)" - The light's tail color, any CSS color.
- `path_color:` (string) - The faint line's color, any CSS color; the muted foreground token when nil.
- `path_opacity:` (float) - default 0.2 - The faint line's opacity, from 0 to 1.
- `path_width:` (float) - default 2 - The line's width, in pixels.
- `repeat:` (integer) - Crossings after the first; nil repeats forever.
- `repeat_delay:` (float) - default 0 - Seconds between crossings.
- `reverse:` (boolean) - default false - Runs the light from right to left across the container.
- `start_x_offset:` (float) - default 0 - Moves the start right of its element's center, in pixels.
- `start_y_offset:` (float) - default 0 - Moves the start below its element's center, in pixels.
- `to:` (string) - required - The id of the element the beam ends at, inside the same container.
- PART `magicui-animated-beam` - The aria-hidden svg covering its positioned container
- PART `magicui-animated-beam-path` - The faint line between the two ends, drawn by the controller
- PART `magicui-animated-beam-light` - The gradient band that crosses the container, seen through the line | vars: --magicui-animated-beam-duration (one crossing, with the repeat delay); --magicui-animated-beam-delay (the wait before the first crossing); --magicui-animated-beam-repeat (how many crossings, or infinite); --magicui-animated-beam-ease (the crossing's easing)
- PART `magicui-animated-beam-trace` - The line again, inside the mask the light shows through
- WIRING root: `community--magicui-animated-beam` registers; values from, to, curvature, start_x_offset, start_y_offset, end_x_offset, end_y_offset
- WIRING path: `community--magicui-animated-beam` targets path
- WIRING trace: `community--magicui-animated-beam` targets path
- RULE: Place it inside the relative container that holds both ends; from: and to: are their ids, and the ends take z-10 to sit over the line.
- RULE: One beam per connection: reverse: runs the light right to left, curvature: bends the line, the offsets move its ends off center.
