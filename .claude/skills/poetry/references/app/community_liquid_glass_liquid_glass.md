# community_liquid_glass_liquid_glass - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_liquid_glass (`liquid_glass_liquid_glass`)

Class: Community::LiquidGlassLiquidGlass::Component - BEM block `community-liquid_glass_liquid_glass`.
- `material:` (symbol) - one of clear|tinted, default "clear", required - :clear bends the page behind it; :tinted is painted in the surface's own CSS background.
- `backdrop:` (string) - Clear glass: a selector of the ancestor whose content it bends (the page when unset).
- `blur:` (float) - default 0.0 - Clear glass: a frost of this many px over what it shows.
- `disabled:` (boolean) - default false - Keeps the surface's CSS look and draws no glass.
- `droplet:` (symbol) - one of none|apart|merged, default "none" - :apart or :merged: the surface's data-liquid-glass-drop child as a gooey droplet.
- `except:` (string) - Clear glass: a selector of elements left out of what it bends.
- `live:` (boolean) - default false - Clear glass: paints what lies behind it again on every frame (animated content).
- `optics:` (any) - Fine tuning, the original's GlassOptics with snake_case keys: tint_color:, border_color:, border_alpha:, refraction:, saturation:, shadow:, dark: { tint: } and the rest.
- `pull:` (boolean) - default true - Held and dragged, it follows the pointer a little way and swings back.
- `pulse_hold:` (float) - How long a pulse stays swollen, in seconds (0.16 when unset).
- `rest_height:` (float) - Shades the glass as if it were this many px tall (its own height when unset).
- `slack:` (any) - Clear glass that travels over a still page: px of room in its picture of the page, or { x:, y:, fixed_width: }.
- `swell:` (boolean) - default true - Swells under the pointer and grows when pressed.
- `tag:` (symbol) - default "div" - The surface's element.
- `tint:` (float) - default 0.6 - Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid).
- `trigger:` (string) - A selector of the ancestor that takes the hover and the press (the surface when unset).
- PART `liquid-glass-liquid-glass` - The glass's host: its CSS look until the glass draws | states: data-liquid-glass-host (always - marks the host the glass reads); data-material=clear|tinted (always - material:); data-liquid-glass-ready (once the glass's first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured: the colour it ends up)
- PART `liquid-glass-liquid-glass-canvas` - The canvas the glass is drawn in, placed and sized by the controller
- WIRING root: `community--liquid-glass-liquid-glass` registers; values material, tint, blur, swell, pull, live (if live), disabled (if disabled), backdrop (if backdrop), slack (if slack), except (if except), trigger (if trigger), rest_height (if rest_height), droplet (if droplet?), optics (if optics), pulse_hold (if pulse_hold)
- WIRING canvas: `community--liquid-glass-liquid-glass` targets canvas
- RULE: The block is the surface's content; class: sizes it and gives its corners (rounded-full unless told otherwise).
- RULE: Tinted glass takes its colour from the surface's own CSS background: pass a bg-* class with material: :tinted.
- RULE: To make another component's root glass, merge host_data(...) into its data:, add host_class to its classes and render tag.canvas(**canvas_attributes) inside it; never render liquid_glass_liquid_glass inside a button.
- RULE: Focus rings on a glass host are outlines (outline-ring): once the glass draws, its box-shadow is dropped.
