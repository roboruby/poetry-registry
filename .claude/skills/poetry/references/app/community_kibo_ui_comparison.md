# community_kibo_ui_comparison - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_comparison (`kibo_ui_comparison`)

Class: Community::KiboUiComparison::Component - BEM block `community-kibo_ui_comparison`.
- `label:` (string) - The slider's accessible name; defaults to Comparison slider.
- `mode:` (symbol) - one of drag|hover, default "drag" - drag moves the handle while pressing and moving; hover follows the mouse.
- `position:` (float) - default 50 - Where the handle starts, 0 to 100 percent from the left.
Slots: left_item (A layer clipped from the handle to the right edge: any content, filling the frame.), right_item (A layer clipped from the left edge to the handle: any content, filling the frame.), handle (Replaces the default handle's content, centred on the split in a 40px wide full-height box.).
- PART `kibo-ui-comparison` - The frame: a slider holding both items and the handle | states: data-mode=drag|hover (always); data-dragging (set while a drag is in progress) | vars: --kibo-ui-comparison-position (the handle's position, a percentage from the left)
- PART `kibo-ui-comparison-left` - The left item, clipped from the handle to the right edge
- PART `kibo-ui-comparison-right` - The right item, clipped from the left edge to the handle
- PART `kibo-ui-comparison-handle` - The 40px wide full-height box centred on the split
- WIRING root: `community--kibo-ui-comparison` registers; values position, mode; actions start on pointerdown, move on pointermove, stop on pointerup, stop on pointercancel, stop on pointerleave, key on keydown
- RULE: with_left_item is clipped from the handle to the right edge and with_right_item from the left edge to the handle: the left item shows on the right of the handle, as in the original.
- RULE: The frame has no height of its own: pass class: with an aspect or a height.
- RULE: Listen for community--kibo-ui-comparison:change (detail { value }), :drag-start and :drag-end.
- RULE: with_handle replaces the default grip; position the content inside it, it is centred on the split.
