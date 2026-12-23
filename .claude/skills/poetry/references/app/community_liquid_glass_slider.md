# community_liquid_glass_slider - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_slider (`liquid_glass_slider`)

Class: Community::LiquidGlassSlider::Component - BEM block `community-liquid_glass_slider`.
- `color:` (string) - The fill: any CSS colour or var() (the theme's primary when unset).
- `dispersion:` (float) - default 0.12 - The held lens's colour fringing.
- `end_icon:` (symbol) - A Lucide icon after the track.
- `label:` (string) - default "Volume" - The text above the track, which names it; blank hides it.
- `lens_scale:` (float) - default 1.0 - The held lens's size, 0.57 (no taller than the pill) to 1; its optics shrink with it.
- `magnification:` (float) - default 0.0 - The held lens's zoom.
- `max:` (float) - default 100.0 - The track's upper bound; must exceed min:.
- `min:` (float) - default 0.0 - The track's lower bound.
- `motion_smoothing:` (float) - default 30.0 - How tightly the glass follows the value.
- `motion_stretch:` (float) - default 3.0 - How much the glass squashes and stretches with its speed.
- `name:` (string) - required - The form name the hidden input submits the value under.
- `press_bounce:` (float) - default 0.4 - The bounce of that spring, 0 to 1.
- `press_speed:` (float) - default 16.0 - The speed of the spring that opens and closes the lens.
- `refraction:` (float) - default 37.0 - How far the held lens bends what lies beneath.
- `rest_frost:` (float) - default 1.0 - The thumb at rest: 1 a white pill, 0 clear glass.
- `rim_intensity:` (float) - default 0.55 - The rim light of the lens.
- `show_value:` (boolean) - default true - Shows the value beside the label, its digits rolling to each new value.
- `size:` (symbol) - one of sm|md|lg|xl, default "md" - :sm, :md, :lg or :xl: a track 8, 12, 18 or 26 px tall.
- `start_icon:` (symbol) - A Lucide icon before the track (the original's names too: close, volume).
- `step:` (float) - default 1.0 - The step a key and a drag move it by.
- `value:` (float) - default 50.0 - The value when rendered.
- PART `liquid-glass-slider` - The field: the label row over the track row | states: data-size=sm|md|lg|xl (always - size:); data-color (set when color: is); data-liquid-glass-slider-ready (once the glass has drawn: Poetry's slider gives way to the canvas) | vars: --liquid-glass-slider-fill (The fill: color:, else the theme's primary); --liquid-glass-slider-track (The track: the foreground at 18%)
- PART `liquid-glass-slider-header` - The row of the label and the value
- PART `liquid-glass-slider-label` - The label, which names the slider
- PART `liquid-glass-slider-row` - The track between its icons
- PART `liquid-glass-slider-area` - Holds Poetry's slider and the canvas; takes the press and the drag, and shows the focus ring
- PART `liquid-glass-slider-canvas` - The canvas the track, the fill and the glass are drawn in
- WIRING root: `community--liquid-glass-slider` registers; values size, min, max, step, color (if color?), rest_frost, lens_scale, refraction, dispersion, rim_intensity, magnification, motion_stretch, motion_smoothing, press_speed, press_bounce
- WIRING label: `community--liquid-glass-slider` actions focus on click
- WIRING area: `community--liquid-glass-slider` actions press on pointerdown, move on pointermove, release on pointerup/pointercancel; targets area
- WIRING canvas: `community--liquid-glass-slider` targets canvas
- RULE: name: is required: it is what the hidden input submits the value under.
- RULE: label: names the slider and sits above the track; with label: blank, pass aria: { label: } (or "aria-label":).
- RULE: Listen for poetry:slider:change (every move) or poetry:slider:commit on the root, as with Poetry's slider.
- RULE: color: is any CSS colour or var() for the fill; unset, the fill is the theme's primary.
