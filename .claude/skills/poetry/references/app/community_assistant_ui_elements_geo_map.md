# community_assistant_ui_elements_geo_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_geo_map (`assistant_ui_elements_geo_map`)

Class: Community::AssistantUiElementsGeoMap::Component - BEM block `community-assistant_ui_elements_geo_map`.
- `height:` (integer) - default 260 - The map's height in pixels.
- `map_styles:` (any) - { light:, dark: } MapLibre style URLs or hashes, passed to mapcn-map; OpenFreeMap by default. Also taken as styles:.
- `places:` (any) - default [] - The places: [{id:, lat:, lng:, label:, description:}].
- `routes:` (any) - default [] - Lines between points: [{id:, points: [[lat, lng], ...], label:}].
- `selected_id:` (string) - The place shown as selected; the first valid place when omitted.
- `theme:` (string) - one of light|dark|auto, default "auto" - light, dark, or auto (the page's .dark class).
- PART `assistant-ui-elements-geo-map` - The paper card
- PART `assistant-ui-elements-geo-map-map` - The map's box, a labelled region; aria-busy until the map has loaded
- PART `assistant-ui-elements-geo-map-loading` - The "Loading map" text, until the map has loaded
- PART `assistant-ui-elements-geo-map-controls` - The zoom in and out buttons at the top left, hidden until the map has loaded
- PART `assistant-ui-elements-geo-map-places` - The ordered list of places
- PART `assistant-ui-elements-geo-map-place` - One place's button; aria-current="true" on the selected place
- PART `assistant-ui-elements-geo-map-label` - A place's name
- PART `assistant-ui-elements-geo-map-description` - A place's description
- PART `assistant-ui-elements-geo-map-coordinates` - A place's latitude and longitude, to four places
- PART `assistant-ui-elements-geo-map-marker` - A place's marker on the map | states: data-selected (the selected place)
- WIRING root: `community--assistant-ui-elements-geo-map` registers; values places, routes, selected; actions reapply on turbo:morph-element
- WIRING map: `community--assistant-ui-elements-geo-map` targets map
- WIRING controls: `community--assistant-ui-elements-geo-map` targets controls
- WIRING loading: `community--assistant-ui-elements-geo-map` targets loading
- WIRING place: `community--assistant-ui-elements-geo-map` actions pick on click
- WIRING zoom_in: `community--assistant-ui-elements-geo-map` actions zoomIn on click
- WIRING zoom_out: `community--assistant-ui-elements-geo-map` actions zoomOut on click
- RULE: places: is [{id:, lat:, lng:, label:, description:}]; routes: is [{id:, points: [[lat, lng], ...], label:}].
- RULE: Points are [latitude, longitude] as in the original; places with invalid coordinates are left out.
- RULE: Listen for community--assistant-ui-elements-geo-map:select ({ id }) to follow the person's pick.
