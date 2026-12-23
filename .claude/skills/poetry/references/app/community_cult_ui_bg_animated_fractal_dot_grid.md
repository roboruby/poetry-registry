# community_cult_ui_bg_animated_fractal_dot_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_bg_animated_fractal_dot_grid (`cult_ui_bg_animated_fractal_dot_grid`)

Class: Community::CultUiBgAnimatedFractalDotGrid::Component - BEM block `community-cult_ui_bg_animated_fractal_dot_grid`.
- `dot_color:` (string) - default "#6464ff" - The dots' colour: any CSS colour, a theme token included.
- `dot_opacity:` (float) - default 0.3 - The dots' opacity, 0 to 1; a dot in the wave glows up to twice as strong.
- `dot_size:` (float) - default 4.0 - Each dot's diameter in pixels; three quarters of it in a window under 768 px, nine tenths under 1024.
- `dot_spacing:` (float) - default 20.0 - Pixels from one dot to the next; half as much again in a window under 768 px, a quarter more under 1024.
- `glow_color:` (string) - default "#6464ff" - The colour of the dots in the wave and of the pointer's glow.
- `mouse_glow:` (boolean) - default true - A soft glow in the glow colour that follows the pointer.
- `noise:` (boolean) - default true - Lays a grain of turbulence over the dots.
- `noise_opacity:` (float) - default 0.03 - The grain's opacity, 0 to 1.
- `performance:` (symbol) - default "high" - The level the grid starts at: high draws every dot, medium every second, low every third. While it runs, the frame rate it measures each second sets the level (under 30 low, under 50 medium).
- `wave_intensity:` (float) - default 30.0 - How far, in pixels, the wave pushes a dot.
- `wave_radius:` (float) - default 200.0 - The wave's reach round the pointer, in pixels.
- PART `cult-ui-bg-animated-fractal-dot-grid` - The positioned box the grid fills; its height comes from class:
- PART `cult-ui-bg-animated-fractal-dot-grid-layer` - The decorative layer over the whole box: canvas, grain and glow, fading in
- PART `cult-ui-bg-animated-fractal-dot-grid-canvas` - The canvas the dots are drawn on, over the muted surface
- PART `cult-ui-bg-animated-fractal-dot-grid-noise` - The grain over the dots, hidden when noise: is off
- PART `cult-ui-bg-animated-fractal-dot-grid-grain` - The rectangle the turbulence fills, at the grain's opacity
- PART `cult-ui-bg-animated-fractal-dot-grid-glow` - The pointer's glow, hidden when mouse_glow: is off
- PART `cult-ui-bg-animated-fractal-dot-grid-halo` - The glow's wide, blurred circle
- PART `cult-ui-bg-animated-fractal-dot-grid-spot` - The glow's small, bright circle
- PART `cult-ui-bg-animated-fractal-dot-grid-content` - The content above the grid
- WIRING root: `community--cult-ui-bg-animated-fractal-dot-grid` registers; values dot_size, dot_spacing, dot_opacity, wave_intensity, wave_radius, dot_color, glow_color, noise, noise_opacity, mouse_glow, performance; actions command on command
- WIRING canvas: `community--cult-ui-bg-animated-fractal-dot-grid` targets canvas
- WIRING noise: `community--cult-ui-bg-animated-fractal-dot-grid` targets noise
- WIRING grain: `community--cult-ui-bg-animated-fractal-dot-grid` targets grain
- WIRING glow: `community--cult-ui-bg-animated-fractal-dot-grid` targets glow
- RULE: A decorative background that fills its own box: give it a height with class: (h-svh, h-[500px]) and put the page's content in its block, which sits above the dots.
- RULE: dot_color: and glow_color: take any CSS colour, theme tokens such as var(--chart-1) included; the dots' opacity comes from dot_opacity:, not from the colour.
- RULE: With an id:, a control on the page tunes it at once: data-cult-ui-bg-animated-fractal-dot-grid-for: the id and data-cult-ui-bg-animated-fractal-dot-grid-option: an option's name, on a poetry_slider, a poetry_switch, a poetry_select or an input. A button with command: "--copy" and commandfor: the id copies the helper call that draws the grid as it is.
