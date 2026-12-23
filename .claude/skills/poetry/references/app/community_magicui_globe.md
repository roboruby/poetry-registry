# community_magicui_globe - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_globe (`magicui_globe`)

Class: Community::MagicuiGlobe::Component - BEM block `community-magicui_globe`.
- `config:` (any) - default {} - The original's config: the globe kernel's options, by its own names (theta:, dark:, diffuse:, mapSamples:, mapBrightness:, baseColor:, markerColor:, glowColor:, markers:, scale:, offset:, opacity:), over the port's own; a colour given here holds in both schemes.
- `label:` (string) - default "A turning globe" - What the globe shows, for a screen reader.
- `marker_color:` (string) - default "var(--chart-1)" - Any CSS colour for the markers.
- `markers:` (any) - default [{"location" => [14.5995, 120.9842], "size" => 0.03}, {"location" => [19.076, 72.8777], "size" => 0.1}, {"location" => [23.8103, 90.4125], "size" => 0.05}, {"location" => [30.0444, 31.2357], "size" => 0.07}, {"location" => [39.9042, 116.4074], "size" => 0.08}, {"location" => [-23.5505, -46.6333], "size" => 0.1}, {"location" => [19.4326, -99.1332], "size" => 0.1}, {"location" => [40.7128, -74.006], "size" => 0.1}, {"location" => [34.6937, 135.5022], "size" => 0.05}, {"location" => [41.0082, 28.9784], "size" => 0.06}] - [{ location: [latitude, longitude], size: }, ...]
- PART `magicui-globe` - The square the globe fills, absolutely positioned in its parent
- PART `magicui-globe-canvas` - The canvas the globe is drawn on; it drags and takes the arrow keys
- WIRING root: `community--magicui-globe` registers; values markers, config
- WIRING canvas: `community--magicui-globe` actions grab on pointerdown, release on pointerup, release on pointerout, release on pointercancel, move on pointermove, turn on keydown; targets canvas
- RULE: The globe is absolutely positioned: put it in a relative parent with a height, and move it with class: (top-28).
- RULE: markers: is [{ location: [latitude, longitude], size: 0.01..0.2 }]. The globe is a picture: give it label: or name the places in text beside it.
