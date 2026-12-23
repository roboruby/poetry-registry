# community_cult_ui_shader_lens_blur - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_shader_lens_blur (`cult_ui_shader_lens_blur`)

Class: Community::CultUiShaderLensBlur::Component - BEM block `community-cult_ui_shader_lens_blur`.
- `colors:` (any) - default ["#D5F981", "#A1BBE7", "#F2BAE2", "#68E8FA"] - The gradient's four CSS colours, theme tokens included.
- `enable_hover:` (boolean) - default true - The lens follows the pointer over the frame; off, it moves only while the pointer is pressed.
- `height:` (any) - default "400px" - The frame's height: a CSS length, or a number of pixels.
- `invert_mouse:` (boolean) - default true - The colours turn outside the lens rather than inside it.
- `variation:` (any) - default "triangle" - The shape: :square (an outline), :solid_circle, :hollow_circle or :triangle, or the original's 0 to 3.
- `width:` (any) - default "100%" - The frame's width: a CSS length, or a number of pixels.
- PART `cult-ui-shader-lens-blur` - The black, rounded frame, sized by width: and height:
- PART `cult-ui-shader-lens-blur-canvas` - The canvas the shader draws on, over the whole frame
- PART `cult-ui-shader-lens-blur-label` - The line at the bottom left that says how to interact
- WIRING root: `community--cult-ui-shader-lens-blur` registers; values variation, colors, enable_hover, invert_mouse, width, height, words
- WIRING canvas: `community--cult-ui-shader-lens-blur` targets canvas
- WIRING label: `community--cult-ui-shader-lens-blur` targets label
- RULE: A decorative shader in a black frame, 100% wide and 400px tall by default: width: and height: take a CSS length or a number of pixels.
- RULE: variation: is :square, :solid_circle, :hollow_circle or :triangle (or the original's 0 to 3); colors: takes exactly four CSS colours, theme tokens such as var(--chart-1) included.
- RULE: With an id:, a control on the page tunes it at once: data-cult-ui-shader-lens-blur-for: the id and data-cult-ui-shader-lens-blur-option: variation, color1 to color4, enable_hover, invert_mouse, width or height, on a poetry_select, a cult_ui_color_picker, a poetry_switch, a poetry_slider or an input.
