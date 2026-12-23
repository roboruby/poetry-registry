# community_cult_ui_globe - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_globe (`cult_ui_globe`)

Class: Community::CultUiGlobe::Component - BEM block `community-cult_ui_globe`.
- `arcs:` (any) - default [{"id" => "sf-tokyo", "from" => [37.7595, -122.4367], "to" => [35.6762, 139.6503], "label" => "SF → Tokyo"}, {"id" => "nyc-london", "from" => [40.7128, -74.006], "to" => [51.5074, -0.1278], "label" => "NYC → London"}] - [{ id:, from: [latitude, longitude], to: [latitude, longitude], label: }, ...].
- `label:` (string) - What the globe shows, for a screen reader; by default it names the markers and arcs.
- `markers:` (any) - default [{"id" => "sf", "location" => [37.7595, -122.4367], "label" => "San Francisco"}, {"id" => "nyc", "location" => [40.7128, -74.006], "label" => "New York"}, {"id" => "tokyo", "location" => [35.6762, 139.6503], "label" => "Tokyo"}, {"id" => "london", "location" => [51.5074, -0.1278], "label" => "London"}, {"id" => "sydney", "location" => [-33.8688, 151.2093], "label" => "Sydney"}, {"id" => "capetown", "location" => [-33.9249, 18.4241], "label" => "Cape Town"}, {"id" => "dubai", "location" => [25.2048, 55.2708], "label" => "Dubai"}, {"id" => "saopaulo", "location" => [-23.5505, -46.6333], "label" => "São Paulo"}] - [{ id:, location: [latitude, longitude], label: }, ...]; a label shows as a chip over its place.
- `orbit_phrase:` (string) - A phrase repeated round a ring of text that turns behind the globe; left out by default.
- `title:` (string) - Words in large type over the globe, under scanlines; left out by default.
- PART `cult-ui-globe` - The square the globe fills, centred in its column, up to 520 px
- PART `cult-ui-globe-orbit` - The layer behind the globe that centres the ring of text
- PART `cult-ui-globe-ring` - The SVG ring the orbit phrase runs round; it turns once in 360 seconds
- PART `cult-ui-globe-canvas` - The canvas the globe is drawn on; it drags and takes the arrow keys
- PART `cult-ui-globe-title` - The layer over the globe that centres the title
- PART `cult-ui-globe-heading` - The title's words
- PART `cult-ui-globe-scanlines` - The scanlines laid over the title
- PART `cult-ui-globe-marker` - A marker's chip, held over its place
- PART `cult-ui-globe-arc` - An arc's outlined chip, held over the arc's top
- WIRING root: `community--cult-ui-globe` registers; values markers, arcs
- WIRING canvas: `community--cult-ui-globe` actions grab on pointerdown, drag on pointermove, release on pointerup, release on pointercancel, release on lostpointercapture, slow on pointerenter, resume on pointerleave, turn on keydown; targets canvas
- RULE: A square up to 520 px that centres itself in its column; class: sets another size (max-w-96).
- RULE: markers: is [{ id:, location: [latitude, longitude], label: }] and arcs: is [{ id:, from:, to:, label: }]; a label: becomes a chip held over its place, and id: keeps the chip tied to it (from the label when left out).
- RULE: title: and orbit_phrase: are left out by default; give both for the original's title over the globe and its turning ring.
