# community_mapcn_heatmap - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_mapcn_heatmap (`mapcn_heatmap`)

Class: Community::MapcnHeatmap::Component - BEM block `community-mapcn_heatmap`.
- `center:` (any) - default [-113, 43] - [longitude, latitude] the globe opens on.
- `colors:` (any) - default ["#fff7bc", "#fee391", "#fec44f", "#fe9929", "#d7301f"] - Five CSS colours from low to high density; the original's yellow to red by default.
- `data:` (any) - default "https://maplibre.org/maplibre-gl-js/docs/assets/earthquakes.geojson" - A GeoJSON URL, or a GeoJSON hash of points.
- `map:` (any) - default {} - Further mapcn_map options (theme:, styles:, options:, ...).
- `pitch:` (float) - default 24.0 - Tilt in degrees.
- `title:` (string) - The legend's heading; "Global Earthquakes Heatmap" by default.
- `weight_max:` (float) - default 6.0 - The property value that counts as the hottest.
- `weight_property:` (string) - default "mag" - The numeric feature property that weights the heat and sizes the circles.
- `zoom:` (float) - default 3.2 - The zoom level the map opens at.
- PART `mapcn-heatmap` - The root: a card-coloured box the map fills, the legend over its corner
- PART `mapcn-heatmap-legend` - The legend card: heading, colour ramp, Low and High
- PART `mapcn-heatmap-ramp` - The gradient bar of the five colours
- WIRING root: `community--mapcn-heatmap` registers; values data, colors, property, max
- RULE: The heatmap fills its box: give the root a height (class: "h-[480px]").
- RULE: data: is a GeoJSON URL or a GeoJSON hash of points; weight_property: names the numeric property ("mag" by default) that weights the heat and sizes the circles, from 0 to weight_max:.
- RULE: colors: takes five CSS colours from low to high: the original's yellow to red by default, var(--chart-1) to var(--chart-5) to follow the theme.
