# community_magicui_dotted_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_dotted_map (`magicui_dotted_map`)

Class: Community::MagicuiDottedMap::Component - BEM block `community-magicui_dotted_map`.
- `dot_color:` (string) - default "currentColor" - Any CSS color for the land dots; the text color by default.
- `dot_radius:` (float) - default 0.2 - A dot's radius in map units, and a marker's when it has no size:.
- `height:` (integer) - default 75 - The map's height in map units.
- `label:` (string) - What the map shows, for a screen reader; without it the map is aria-hidden.
- `map_samples:` (integer) - default 5000 - About how many grid points to sample, land and sea; more makes finer dots.
- `marker_color:` (string) - default "var(--chart-1)" - Any CSS color for the markers and their rings.
- `markers:` (any) - default [] - Places to mark: an array of { lat:, lng:, size:, pulse: } hashes.
- `pulse:` (boolean) - default false - Pulses every marker that does not say pulse: false.
- `stagger:` (boolean) - default true - Shifts every other row half a step, for a honeycomb grid.
- `width:` (integer) - default 150 - The map's width in map units; with height: it sets the aspect.
Slots: marker_overlay (SVG drawn over each marker, the original's renderMarkerOverlay: the block is called once per marker with a Hash of the marker's own keys (lat:, lng:, size:, pulse: and any of yours) and where it was drawn, x:, y: and r: in map units, and its index:.; with_marker_overlay yields NOTHING to the block - no |param|, write content directly).
- PART `magicui-dotted-map` - The svg, as wide as its parent at the map's aspect
- PART `magicui-dotted-map-dots` - The group of land dots, filled with dot_color
- PART `magicui-dotted-map-marker` - One marker: its dot and, when it pulses, its rings
- PART `magicui-dotted-map-overlay` - What with_marker_overlay draws for one marker, after it
- PART `magicui-dotted-map-ring` - A ring spreading out of a pulsing marker | vars: --magicui-dotted-map-r (the marker's radius, where the ring starts); --magicui-dotted-map-to (the radius the ring spreads to); --magicui-dotted-map-delay (when the ring starts)
- RULE: markers: is an array of { lat:, lng: } hashes, each with an optional size: (the dot's radius in map units) and pulse: (true or false, overriding pulse:).
- RULE: The map is a picture: give it label: or name the places in text beside it; without label: it is hidden from screen readers.
- RULE: It fills its parent's width at the width:height aspect; the dots take the text color (text-* class), the markers marker_color:.
