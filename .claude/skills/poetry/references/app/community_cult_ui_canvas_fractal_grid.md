# community_cult_ui_canvas_fractal_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_canvas_fractal_grid (`cult_ui_canvas_fractal_grid`)

Class: Community::CultUiCanvasFractalGrid::Component - BEM block `community-cult_ui_canvas_fractal_grid`.
- `dot_color:` (string) - default "#6464ff" - The dots' colour: any CSS colour, a theme token included.
- `dot_opacity:` (float) - default 0.3 - The dots' opacity, 0 to 1; a dot in the wave glows up to twice as strong.
- `dot_size:` (float) - default 4.0 - Each dot's diameter in pixels (smaller in a narrow window).
- `dot_spacing:` (float) - default 20.0 - Pixels from one dot to the next (more in a narrow window).
- `enable_gradient:` (boolean) - default false - Draws the gradients under the dots, with a white radial light overlaid on them. Off, as in the original.
- `glow_color:` (string) - default "#6464ff" - The colour of the dots in the wave and of the pointer's glow.
- `gradient_animation_duration:` (float) - default 20.0 - Seconds to pass from the first gradient to the last; the way back takes as long.
- `gradients:` (any) - default [{"center_x" => 50, "center_y" => 50, "stops" => [{"color" => "#FFD6A5", "position" => 0}, {"color" => "#FFADAD", "position" => 25}, {"color" => "#FFC6FF", "position" => 50}, {"color" => "transparent", "position" => 75}]}, {"center_x" => 60, "center_y" => 40, "stops" => [{"color" => "#A0C4FF", "position" => 0}, {"color" => "#BDB2FF", "position" => 25}, {"color" => "#CAFFBF", "position" => 50}, {"color" => "transparent", "position" => 75}]}, {"center_x" => 40, "center_y" => 60, "stops" => [{"color" => "#9BF6FF", "position" => 0}, {"color" => "#FDFFB6", "position" => 25}, {"color" => "#FFAFCC", "position" => 50}, {"color" => "transparent", "position" => 75}]}] - The gradients the layer moves through, in order: each { center_x:, center_y:, stops: [{ color:, position: }] }, numbers in percent of the box. The original's three pastel gradients by default.
- `mouse_glow:` (boolean) - default true - A soft glow in the glow colour that follows the pointer.
- `noise:` (boolean) - default true - Lays a grain of turbulence over the dots.
- `noise_opacity:` (float) - default 0.03 - The grain's opacity, 0 to 1.
- `performance:` (symbol) - default "high" - The level the dots start at: high draws every dot, medium every second, low every third; the frame rate measured while they run moves it.
- `wave_intensity:` (float) - default 30.0 - How far, in pixels, the wave pushes a dot.
- `wave_radius:` (float) - default 200.0 - The wave's reach round the pointer, in pixels.
- PART `cult-ui-canvas-fractal-grid` - The positioned box the background fills; its height comes from class:
- PART `cult-ui-canvas-fractal-grid-layer` - The decorative layer over the whole box, fading in: the gradients, their light and the dots
- PART `cult-ui-canvas-fractal-grid-gradient` - The gradients and the light over them, hidden unless enable_gradient: is true
- PART `cult-ui-canvas-fractal-grid-overlay` - The white radial light overlaid on the gradients
- PART `cult-ui-canvas-fractal-grid-content` - The content above the background
- WIRING root: `community--cult-ui-canvas-fractal-grid` registers; values enable_gradient; actions command on command
- WIRING gradient: `community--cult-ui-canvas-fractal-grid` targets gradient
- RULE: A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and put the page's content in its block, which sits above the dots.
- RULE: The gradient layer is off by default, as in the original: pass enable_gradient: true to draw gradients: under the dots, moving through them in gradient_animation_duration: seconds.
- RULE: With an id:, the dots are cult_ui_bg_animated_fractal_dot_grid with the id <id>-dots and the gradients cult_ui_bg_animated_gradient with the id <id>-gradient: page controls tune them by those ids, as their own docs say. A button with command: "--copy" and commandfor: the id copies this helper's call.
