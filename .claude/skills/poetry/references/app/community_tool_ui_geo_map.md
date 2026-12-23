# community_tool_ui_geo_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_geo_map (`tool_ui_geo_map`)

Class: Community::ToolUiGeoMap::Component - BEM block `community-tool_ui_geo_map`.
- `clustering:` (any) - { enabled: true, radius:, max_zoom:, min_points: }: gathers markers that sit close together into a numbered cluster, as the original's (radius 60, max_zoom 16, min_points 2); off by default.
- `description:` (string) - A line below the title.
- `markers:` (any) - required - The places to pin: hashes with lat, lng and optionally id, label, description, tooltip and icon.
- `routes:` (any) - default [] - Lines to draw: hashes with points (lat and lng) and optionally id, label, description, tooltip (none, hover, always), color, weight, opacity and dash_array.
- `show_zoom_control:` (boolean) - default true - Shows the zoom in and out buttons at the top right.
- `styles:` (any) - default {} - { light:, dark: }: MapLibre style URLs or hashes; OpenFreeMap positron and dark by default.
- `theme:` (symbol) - one of |light|dark - Forces the light or dark map; by default it follows the page's dark class.
- `title:` (string) - The title on the card over the top left of the map.
- `viewport:` (any) - How the map frames itself: {mode: fit, padding, max_zoom, target} or {mode: center, center: {lat, lng}, zoom}.
- PART `tool-ui-geo-map` - The root
- PART `tool-ui-geo-map-marker` - One marker, its tooltip and its popup
- PART `tool-ui-geo-map-tooltip` - A marker's label on hover, focus or always
- PART `tool-ui-geo-map-popup` - A marker's or a route's label and description, opened on click
- PART `tool-ui-geo-map-route` - A route's tooltip, at the middle of its line, and its popup, at the click | states: data-hover (while the pointer is over the route's line); data-open (while its popup is open)
- PART `tool-ui-geo-map-cluster` - A numbered cluster of markers; a click zooms in until it parts
- PART `tool-ui-geo-map-header` - The title card
- PART `tool-ui-geo-map-zoom` - The zoom buttons
- WIRING root: `community--tool-ui-geo-map` registers; values bounds, padding, max_zoom, routes, clustering; actions keydown on keydown, morphed on turbo:morph-element
- WIRING marker: `community--tool-ui-geo-map` targets marker
- WIRING pin: `community--tool-ui-geo-map` actions press on pointerdown, toggle on click
- WIRING route: `community--tool-ui-geo-map` targets route
- WIRING cluster: `community--tool-ui-geo-map` targets cluster
- WIRING close: `community--tool-ui-geo-map` actions close on click
- WIRING zoom_in: `community--tool-ui-geo-map` actions zoomIn on click; targets zoomIn
- WIRING zoom_out: `community--tool-ui-geo-map` actions zoomOut on click; targets zoomOut
- RULE: markers: is a list of hashes with lat and lng, and optionally id, label, description, tooltip (none, hover, always) and icon ({type: dot, color, border_color, radius}, {type: emoji, value, size, bg_color}, {type: image, url, width, height}).
- RULE: routes: is a list of hashes with points (lat and lng, two or more), and optionally id, label, description, tooltip (none, hover, always), color, weight, opacity and dash_array.
- RULE: clustering: {enabled: true, radius, max_zoom, min_points} gathers nearby markers into numbered clusters; off by default.
- RULE: viewport: is {mode: fit, padding, max_zoom, target: markers|routes|all} (the default) or {mode: center, center: {lat, lng}, zoom}.
- RULE: Keys may be camelCase as tool-ui sends them or snake_case. styles: { light:, dark: } takes MapLibre style URLs.
