# community_magicui_lens - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_lens (`magicui_lens`)

Class: Community::MagicuiLens::Component - BEM block `community-magicui_lens`.
- `aria_label:` (string) - The region's accessible name; Zoom Area by default.
- `default_position:` (any) - Where the lens rests while the pointer is away, { x:, y: } in pixels.
- `duration:` (integer) - default 100 - How long the lens takes to appear, in milliseconds.
- `lens_size:` (integer) - default 170 - The lens's diameter in pixels.
- `position:` (any) - Where a static lens sits, { x:, y: } in pixels.
- `static:` (boolean) - default false - Pins the lens at position: and ignores the pointer.
- `zoom_factor:` (float) - default 1.3 - How much the lens magnifies, 1 or more.
- PART `magicui-lens` - The focusable region holding the content and the lens
- PART `magicui-lens-layer` - The zoomed copy, masked to the circle
- WIRING root: `community--magicui-lens` registers; values static, default_x, default_y, has_default; actions enter on pointerenter, move on pointermove, leave on pointerleave, focused on focus, leave on blur, key on keydown
- RULE: zoom_factor: is 1 or more; lens_size: is the circle's diameter in pixels.
- RULE: position: and default_position: are hashes of pixel offsets from the top left, { x: 150, y: 150 }.
