# community_cult_ui_fluted_glass - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_fluted_glass (`cult_ui_fluted_glass`)

Class: Community::CultUiFlutedGlass::Component - BEM block `community-cult_ui_fluted_glass`.
- `alt:` (string) - default "" - The image's description; blank when it is decoration.
- `angle:` (float) - default 0.0 - The ribs' direction in degrees: 0 upright, 90 lying down.
- `blur:` (float) - default 0.0 - Blurs the image along the ribs, 0 to 1.
- `color_back:` (string) - default "#00000000" - The colour behind the image: any CSS colour, transparent by default.
- `color_highlight:` (string) - default "#ffffff" - The tint of each rib's highlight.
- `color_shadow:` (string) - default "#000000" - The tint of each rib's shadow.
- `distortion:` (float) - default 0.5 - How far each rib bends the image, 0 to 1.
- `distortion_shape:` (symbol) - default "prism" - How a rib bends the image: prism, lens, contour, cascade or flat.
- `edges:` (float) - default 0.25 - How much the image's own edges blur and bend, 0 to 1.
- `fit:` (symbol) - default "cover" - How the image fits the box: cover fills it, contain shows it whole, none draws it at the shader's own small size with its edges streaked out.
- `grain_mixer:` (float) - default 0.0 - Grain that breaks the bending up, 0 to 1.
- `grain_overlay:` (float) - default 0.0 - Grain laid over the whole picture, 0 to 1.
- `highlights:` (float) - default 0.1 - How bright the line at each rib's edge is, 0 to 1.
- `margin:` (float) - default 0.0 - A frame of plain image round the glass, 0 to 1 of the box on each side.
- `scale:` (float) - default 1.0 - Zooms the image about its centre: 4 shows a quarter of its width.
- `shadows:` (float) - default 0.25 - How dark the ribs' shadows are, 0 to 1.
- `shape:` (symbol) - default "lines" - The ribs' course: lines, lines_irregular, wave, zigzag or pattern.
- `shift:` (float) - default 0.0 - Slides the image within every rib, -1 to 1.
- `size:` (float) - default 0.5 - The ribs' width, 0 to 1: 0 slices the image into 200, 1 into 5.
- `src:` (string) - required - The image's address; the shader needs it to answer CORS.
- `stretch:` (float) - default 0.0 - Stretches the image along each rib's edges, 0 to 1.
- PART `cult-ui-fluted-glass` - The box the glass fills: w-full at 16:9 unless class: sizes it; data-drawn once the shader has drawn
- PART `cult-ui-fluted-glass-image` - The image itself, fitted by fit:: what shows until the shader draws, and without WebGL2
- PART `cult-ui-fluted-glass-canvas` - The canvas the shader draws on, over the image
- WIRING root: `community--cult-ui-fluted-glass` registers; values src, fit, color_back, color_shadow, color_highlight, size, shadows, highlights, angle, shape, distortion_shape, distortion, shift, stretch, blur, edges, margin, grain_mixer, grain_overlay, scale; actions command on command
- WIRING image: `community--cult-ui-fluted-glass` targets image
- WIRING canvas: `community--cult-ui-fluted-glass` targets canvas
- RULE: An image behind fluted glass: src: is the image's address (it must answer CORS for the shader to draw it; the plain image shows otherwise), alt: describes it or leave it blank for decoration. The box is w-full at 16:9; class: sizes it (absolute inset-0 size-full to fill a positioned frame).
- RULE: The shader's options keep the original's defaults; PRESETS[:default|:abstract|:waves|:folds] are the library's presets as options to splat into the helper.
- RULE: With an id:, page controls tune it at once: data-cult-ui-fluted-glass-for: the id and data-cult-ui-fluted-glass-option: an option's name on a poetry_slider, poetry_select, poetry_toggle_group or input; a form with the -for attribute applies its option fields when submitted; a button with command: "--set" applies the JSON options in its value, "--reset" puts back the page's own.
