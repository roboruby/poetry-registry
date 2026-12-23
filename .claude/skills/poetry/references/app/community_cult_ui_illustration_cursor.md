# community_cult_ui_illustration_cursor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_cursor (`cult_ui_illustration_cursor`)

Class: Community::CultUiIllustrationCursor::Component - BEM block `community-cult_ui_illustration_cursor`.
- `color:` (string) - default "#2563eb" - The arrow's and the pill's colour, any CSS colour.
- `delay:` (boolean) - default false - Bring the cursor in 800 ms after the page loads, from blurred and transparent.
- `name:` (string) - required - The person's name, written on the pill.
- `side:` (string) - one of left|right, default "left" - Which way the arrow faces: left, or right (mirrored).
- PART `cult-ui-illustration-cursor` - The cursor, absolutely positioned and ignoring the pointer
- PART `cult-ui-illustration-cursor-float` - The arrow and the pill, which drift and fade in
- PART `cult-ui-illustration-cursor-glyph` - The arrow, hidden from assistive technology
- PART `cult-ui-illustration-cursor-label` - The pill holding the name
- WIRING root: `community--cult-ui-illustration-cursor` registers
- WIRING float: `community--cult-ui-illustration-cursor` targets float
- RULE: name: is required and is the label; color: is any CSS colour and paints the arrow and the pill.
- RULE: The root is absolutely positioned and ignores the pointer: place it with class: (left, top, bottom) inside a relative box.
- RULE: side: :right turns the arrow to face the other way and puts the pill after it on that side.
