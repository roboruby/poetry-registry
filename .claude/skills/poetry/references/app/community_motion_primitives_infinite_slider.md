# community_motion_primitives_infinite_slider - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_infinite_slider (`motion_primitives_infinite_slider`)

Class: Community::MotionPrimitivesInfiniteSlider::Component - BEM block `community-motion_primitives_infinite_slider`.
Content block REQUIRED (the items that scroll) - a blockless call raises.
- `direction:` (symbol) - one of left|right|up|down, default "left" - left, right, up or down.
- `duration:` (integer) - default 40 - Seconds for one loop, until speed: is measured or without it.
- `gap:` (integer) - default 16 - Pixels between items and between copies.
- `hover_duration:` (integer) - Seconds for one loop while the pointer is over it; unset keeps the pace.
- `label:` (string) - The region's accessible name.
- `pausable:` (boolean) - default true - Renders the pause control.
- `speed:` (float) - Pixels per second, measured in the browser; set, it takes over from duration:.
- `speed_on_hover:` (float) - Pixels per second while the pointer is over the items.
- PART `motion-primitives-infinite-slider` - The wrapper that carries the gap and the pace
- WIRING root: `community--motion-primitives-infinite-slider` registers; values speed (if speed), speed_on_hover (if speed_on_hover), duration, hover_duration (if hover_duration), gap, vertical
- RULE: Items carry no ids and no controls the reader needs: the loop copies them.
- RULE: Keep pausable: true; a loop longer than five seconds needs a pause control.
- RULE: speed: and speed_on_hover: are pixels per second (the original's 100 is a calm pace); duration: is the fallback before the browser measures.
