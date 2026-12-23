# community_motion_primitives_image_comparison - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_image_comparison (`motion_primitives_image_comparison`)

Class: Community::MotionPrimitivesImageComparison::Component - BEM block `community-motion_primitives_image_comparison`.
- `enable_hover:` (boolean) - default false - Moves the slider with the mouse, without pressing.
- `label:` (string) - The slider's accessible name; defaults to Image comparison.
- `left_alt:` (string) - default "" - The left image's alt text.
- `left_src:` (string) - required - The image shown left of the slider.
- `position:` (float) - default 50 - Where the slider starts, 0 to 100 percent from the left.
- `right_alt:` (string) - default "" - The right image's alt text.
- `right_src:` (string) - required - The image shown right of the slider.
- `slider_class:` (string) - Classes for the slider line, such as w-0.5 bg-background/30 backdrop-blur-xs.
- `spring:` (symbol) - one of gentle|snappy|bouncy - Moves the slider on a spring (gentle, snappy or bouncy); unset follows exactly.
- PART `motion-primitives-image-comparison` - The frame holding both images and the slider | states: data-hover (the mouse moves the slider without pressing) | vars: --image-comparison-position (the slider's position, a percentage from the left)
- PART `motion-primitives-image-comparison-left` - The image left of the slider
- PART `motion-primitives-image-comparison-right` - The image right of the slider
- PART `motion-primitives-image-comparison-slider` - The slider line, a keyboard slider, holding the content block
- WIRING root: `community--motion-primitives-image-comparison` registers; values position, hover, spring; actions start on pointerdown, move on pointermove, stop on pointerup, stop on pointercancel, stop on pointerleave
- WIRING slider: `community--motion-primitives-image-comparison` actions key on keydown; targets slider
- RULE: left_src: shows left of the slider, right_src: right of it; give each an alt: that says what it shows.
- RULE: The frame has no height of its own beyond its aspect-[16/10] default: pass class: with an aspect or a height to change it.
- RULE: slider_class: styles the slider line; the content block is drawn inside it, for a handle.
