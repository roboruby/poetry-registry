# community_manifest_map_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_map_carousel (`manifest_map_carousel`)

Class: Community::ManifestMapCarousel::Component - BEM block `community-manifest_map_carousel`.
- `center:` (any) - default [37.7899, -122.4034] - [latitude, longitude] the map opens on.
- `display_mode:` (symbol) - one of inline|pip|fullscreen, default "inline" - inline (map with a carousel), pip (the same) or fullscreen (list, filters and map side by side).
- `filters:` (any) - default [] - Fullscreen filter sections: { id:, title:, options:, field:, match: }.
- `locations:` (any) - default [] - The places: hashes of name, subtitle, image, price, price_label, price_subtext, rating, link and coordinates: [lat, lng].
- `map_height:` (string) - default "504px" - The height of the inline map, any CSS length.
- `styles:` (any) - default {} - { light:, dark: } MapLibre style URLs for mapcn_map; OpenFreeMap positron and dark by default.
- `title:` (string) - The heading over the list in fullscreen.
- `zoom:` (float) - default 14.0 - The zoom the map opens at, on the original's scale.
- PART `manifest-map-carousel` - The root: the bordered map box inline, the split screen in fullscreen
- PART `manifest-map-carousel-marker` - A price marker on the map (a button); data-selected when its place is
- PART `manifest-map-carousel-carousel` - The draggable row of cards over the bottom of the inline map
- PART `manifest-map-carousel-card` - A place's card (a button), in the carousel or the list; data-selected when picked
- PART `manifest-map-carousel-list` - The fullscreen column: header, list and filter panel
- PART `manifest-map-carousel-filters` - The filter panel that slides over the list
- WIRING root: `community--manifest-map-carousel` registers; values mode; actions reapply on turbo:morph-element
- RULE: Each location is a hash: name, subtitle, image, price, price_label, price_subtext, rating, link, and coordinates: [latitude, longitude] (required). center: is [latitude, longitude] too, as in the original.
- RULE: zoom: is on the original's zoom scale (14 is a neighbourhood); the map shows it one MapLibre level lower, the same view.
- RULE: filters: (fullscreen) is a list of { id:, title:, options:, field:, match: }. A location passes a section when any checked option matches it: match: ->(location, option) { ... }, or by default the location's field (field:, else id:) equals or includes the option.
