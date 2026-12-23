# community_mapcn_choropleth - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_mapcn_choropleth (`mapcn_choropleth`)

Class: Community::MapcnChoropleth::Component - BEM block `community-mapcn_choropleth`.
- `base:` (string) - default "var(--muted)" - Fill for countries with no value.
- `center:` (any) - default [12, 28] - [longitude, latitude] the map opens on.
- `controls:` (boolean) - default true - The zoom in and out buttons.
- `geojson:` (string) - default "https://cdn.jsdelivr.net/gh/nvkelso/natural-earth-vector@v5.1.2/geojson/ne_110m_admin_0_countries.geojson" - The GeoJSON FeatureCollection the countries come from (Natural Earth 1:110m by default).
- `hover:` (string) - default "var(--foreground)" - Fill for the country under the pointer, and the tooltip's dot.
- `max_zoom:` (float) - default 4.0 - The closest the map zooms in.
- `metric:` (string) - default "Value" - The tooltip's label for the number.
- `min_zoom:` (float) - default 1.0 - The farthest the map zooms out.
- `property:` (string) - default "NAME_LONG" - The feature property values: is keyed by.
- `ramp:` (any) - default ["color-mix(in oklab, var(--foreground) 20%, var(--background))", "color-mix(in oklab, var(--foreground) 40%, var(--background))", "color-mix(in oklab, var(--foreground) 60%, var(--background))", "color-mix(in oklab, var(--foreground) 80%, var(--background))"] - Four CSS colours, low to high; the foreground mixed into the background by default.
- `stops:` (any) - Five numbers, base to the ramp's last colour; by default 0 to the largest value in even steps.
- `title:` (string) - The legend's heading ("Visitors by country"); no heading when blank.
- `values:` (any) - default {} - { "Country name" => number }, keyed by the feature's property:.
- `zoom:` (float) - default 1.4 - The zoom level the map opens at.
- PART `mapcn-choropleth` - The card-coloured box around the map and the legend
- PART `mapcn-choropleth-tooltip` - The popover that follows the pointer over a country with a value; hidden while none is
- PART `mapcn-choropleth-tooltip-name` - The hovered country's name
- PART `mapcn-choropleth-tooltip-value` - The hovered country's number
- PART `mapcn-choropleth-controls` - The zoom in and zoom out buttons at the bottom right
- PART `mapcn-choropleth-legend` - The heading, the ramp's gradient and its Low and High labels
- PART `mapcn-choropleth-list` - The values as a list, for a screen reader
- WIRING root: `community--mapcn-choropleth` registers; values id, geojson, property, values, stops, base, ramp, hover
- WIRING tooltip: `community--mapcn-choropleth` targets tooltip
- WIRING tooltip_name: `community--mapcn-choropleth` targets name
- WIRING tooltip_value: `community--mapcn-choropleth` targets value
- WIRING zoom_in: `community--mapcn-choropleth` actions zoomIn on click
- WIRING zoom_out: `community--mapcn-choropleth` actions zoomOut on click
- RULE: values: maps the features' property: (NAME_LONG in Natural Earth by default) to a number; countries missing from it take base:.
- RULE: The map fills its box: give the root a height (class: "h-[480px]") or a parent with one.
- RULE: base:, ramp: (four colours, low to high) and hover: take any CSS colour, theme tokens included.
