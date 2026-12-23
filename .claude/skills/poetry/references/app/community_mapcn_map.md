# community_mapcn_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_mapcn_map (`mapcn_map`)

Class: Community::MapcnMap::Component - BEM block `community-mapcn_map`.
- `bearing:` (float) - default 0.0 - Rotation in degrees.
- `blank:` (boolean) - default false - No basemap: a transparent canvas for your own layers (a tinted sphere on a globe). Ignored when styles: is given.
- `center:` (any) - default [0, 0] - [longitude, latitude] the map opens on.
- `label:` (string) - What the map shows, for a screen reader; "Map" by default.
- `library:` (string) - default "https://cdn.jsdelivr.net/npm/maplibre-gl@6.15.0/dist/maplibre-gl.mjs" - Where MapLibre GL's ES module is imported from: a URL, or a bare specifier the host's importmap pins ("maplibre-gl").
- `loading:` (boolean) - default false - Keeps the loader over the map, for data still on its way.
- `options:` (any) - default {} - Further MapLibre MapOptions, with MapLibre's camelCase keys.
- `pitch:` (float) - default 0.0 - Tilt in degrees.
- `projection:` (symbol) - one of |mercator|globe - mercator (the default) or globe.
- `region:` (boolean) - default true - The root is a region named by label:. false leaves out the role and the name, for a host whose own box around the map is the labelled region.
- `styles:` (any) - default {} - { light:, dark: }, each a MapLibre style URL or style hash; OpenFreeMap by default.
- `stylesheet:` (any) - default "https://cdn.jsdelivr.net/npm/maplibre-gl@6.15.0/dist/maplibre-gl.css" - MapLibre's stylesheet, linked once per page; false when the host links it itself.
- `theme:` (symbol) - one of |light|dark - light or dark; by default the .dark class on <html> (not the system preference).
- `zoom:` (float) - default 0.0 - The zoom level the map opens at.
- PART `mapcn-map` - The root: a relative box the map fills; parts built on this item render inside it
- PART `mapcn-map-canvas` - The element MapLibre draws into, kept across a Turbo morph
- PART `mapcn-map-loader` - Three pulsing dots over the map until its style has loaded
- PART `mapcn-map-error` - The message shown when MapLibre or WebGL is unavailable
- WIRING root: `community--mapcn-map` registers; values center, zoom, bearing, pitch, theme, light_style, dark_style, blank, projection, options, loading, library, stylesheet
- WIRING canvas: `community--mapcn-map` targets canvas
- WIRING loader: `community--mapcn-map` targets loader
- WIRING error: `community--mapcn-map` targets error
- RULE: The map fills its box: give the root a height (class: "h-96" or an aspect ratio) or a parent with one.
- RULE: center: is [longitude, latitude]. styles: { light:, dark: } takes MapLibre style URLs or style hashes; blank: true draws no basemap, for your own layers.
- RULE: Extra MapLibre options (minZoom, maxBounds, interactive, ...) go in options: with MapLibre's camelCase keys.
