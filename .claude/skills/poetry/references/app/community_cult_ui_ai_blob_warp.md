# community_cult_ui_ai_blob_warp - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_ai_blob_warp (`cult_ui_ai_blob_warp`)

Class: Community::CultUiAiBlobWarp::Component - BEM block `community-cult_ui_ai_blob_warp`.
- `colors:` (any) - default ["#ff0080", "#7928ca", "#00d4ff", "#0070f3"] - The palette, one to ten CSS colours in the order the shader mixes them.
- `distortion:` (float) - default 0.25 - How far the value noise pushes the pattern, 0 to 1.
- `label:` (string) - The avatar's name for assistive technology; without one it is decorative and hidden.
- `proportion:` (float) - default 0.54 - The balance between the colours, 0 to 1.
- `pulse_duration:` (float) - default 5.2 - Seconds for one breath of the frame, larger and turned and back.
- `scale:` (float) - default 0.2 - The zoom of the whole pattern: smaller shows more of it.
- `shape:` (symbol) - default "checks" - The pattern the colours follow: checks, stripes or edge.
- `shape_scale:` (float) - default 1.0 - The size of the pattern's shapes, 0 to 1.
- `softness:` (float) - default 1.0 - How softly one colour blends into the next: 0 is a hard edge, 1 a smooth one.
- `speed:` (float) - default 1.0 - How fast the shader moves: 1 is the original's, 0 holds it still, below 0 runs it back.
- `swirl:` (float) - default 0.8 - How strongly the pattern swirls, 0 to 1.
- `swirl_iterations:` (integer) - default 10 - How many swirls fold into one another, 0 to 20.
- PART `cult-ui-ai-blob-warp` - The round frame: border and muted fill, sized by class:; role=img when labelled
- PART `cult-ui-ai-blob-warp-pulse` - The breathing layer: the palette's gradient, which the canvas covers once it draws
- PART `cult-ui-ai-blob-warp-canvas` - The canvas the shader draws on
- WIRING root: `community--cult-ui-ai-blob-warp` registers; values colors, speed, params
- WIRING canvas: `community--cult-ui-ai-blob-warp` targets canvas
- RULE: A decorative or labelled AI avatar: pass label: when it names the assistant, leave it out beside a name already written. It is size-8; class: sets another size (size-14).
- RULE: colors: takes one to ten CSS colours (the original's four by default; var(--chart-1) and its like follow the theme). speed: is 1 by default and 0 holds the shader still; a script changes it at runtime by writing the root's data-community--cult-ui-ai-blob-warp-speed-value.
- RULE: pulse_duration: sets the breathing loop in seconds; a class can set it instead: [--community-cult-ui-ai-blob-warp-pulse:1.65s].
