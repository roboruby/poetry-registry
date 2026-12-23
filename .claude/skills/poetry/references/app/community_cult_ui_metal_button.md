# community_cult_ui_metal_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_metal_button (`cult_ui_metal_button`)

Class: Community::CultUiMetalButton::Component - BEM block `community-cult_ui_metal_button`.
- `border_radius:` (float) - The corner radius in CSS pixels, for the button and the ring (the button's own when unset).
- `button_class:` (string) - Classes for the button.
- `disable_glow:` (boolean) - default false - Leaves the soft light along the ring out.
- `disabled:` (boolean) - default false - Disables the button.
- `group:` (string) - Words a page control may name this button by (data-cult-ui-metal-button-for), space-separated.
- `href:` (string) - Renders the button as a link to this address.
- `label:` (string) - The accessible name, for a button whose content is not text.
- `metal_variant:` (symbol) - one of button|circle - :button (a 1px ring, shader scale 1.6) or :circle (2px, 1.3, fully rounded); icon sizes take :circle, others :button.
- `paused:` (boolean) - default false - Holds the ring on one frame; the button stays clickable.
- `preset:` (symbol) - one of chromatic|silver|gold, default "chromatic" - The metal: :chromatic, :silver or :gold.
- `ring_css_px:` (float) - The ring's width in CSS pixels (the variant's times scale when unset).
- `scale:` (float) - default 1.0 - Scales the ring's width, the shader's scale and the glow.
- `shader_scale:` (float) - The shader's scale on the ring (the variant's times scale when unset).
- `size:` (symbol) - default "default" - Poetry's button size; the icon sizes need label:.
- `strength:` (float) - default 0.9 - The ring's and the glow's strength, 0 to 1.
- `theme:` (symbol) - one of auto|dark|light, default "auto" - Which tuning of the preset, and the edge's and glow's look; :auto follows the dark class.
- `type:` (symbol) - default "button" - The native button type.
- `variant:` (symbol) - default "default" - Poetry's button variant; its fill is the face inside the ring.
- PART `cult-ui-metal-button` - The wrapper: the metal's state, and what page controls name | states: data-preset=chromatic|silver|gold (always - preset:, then each page control); data-theme=auto|dark|light (always - theme:); data-metal-variant=button|circle (always - metal_variant:); data-paused (while the ring stands still (paused:, a page control, or reduced motion)); data-ready (once the ring is drawn)
- PART `cult-ui-metal-button-ring` - The ring's canvas, inside the button
- PART `cult-ui-metal-button-inner` - The circle variant's outer hairline in the dark scheme
- PART `cult-ui-metal-button-sheen` - A faint inner shade over the face
- PART `cult-ui-metal-button-glow` - The glow's frame: its opacity and blend
- PART `cult-ui-metal-button-glow-canvas` - The glow's canvas, placed round the button by the controller
- PART `cult-ui-metal-button-edge` - The hairline edge over the ring
- WIRING root: `community--cult-ui-metal-button` registers; values preset, theme, strength, paused (if paused), metal_variant, glow (if disable_glow), radius (if border_radius), scale, shader_scale (if shader_scale), ring_width (if ring_css_px)
- WIRING ring: `community--cult-ui-metal-button` targets ring
- WIRING glow_canvas: `community--cult-ui-metal-button` targets glow
- RULE: The block is the button's content; an icon size (size: :"icon-sm") needs label: and takes the circle ring.
- RULE: Change the preset or pause the metal with page controls (data: { cult_ui_metal_button_for: id or group, cult_ui_metal_button_preset: "gold" } or cult_ui_metal_button_pause: "toggle"), never by re-rendering it.
- RULE: variant:, size:, type:, href:, disabled:, label: and every other keyword (data:, aria:, title:) go to the button; id:, class: and style: go to the wrapper; button_class: adds classes to the button.
