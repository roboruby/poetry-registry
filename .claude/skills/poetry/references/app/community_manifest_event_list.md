# community_manifest_event_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_event_list (`manifest_event_list`)

Class: Community::ManifestEventList::Component - BEM block `community-manifest_event_list`.
- `center:` (any) - default [34.0522, -118.2437] - [latitude, longitude] the fullwidth map opens on.
- `events:` (any) - default [] - The events: hashes of manifest_event_card options plus coordinates: [lat, lng].
- `styles:` (any) - default {} - { light:, dark: } MapLibre style URLs for mapcn_map; OpenFreeMap positron and dark by default.
- `title:` (string) - The heading over the events.
- `variant:` (symbol) - one of list|grid|carousel|fullwidth, default "list" - list, grid, carousel or fullwidth (list and filters beside a map).
- `zoom:` (float) - default 12.0 - The fullwidth map's zoom, on the original's scale.
- PART `manifest-event-list` - The root, laid out by variant
- PART `manifest-event-list-track` - The carousel's sliding row of cards
- PART `manifest-event-list-dot` - A carousel dot (a button); data-active on the current slide
- PART `manifest-event-list-row` - A fullwidth row; data-selected while hovered, focused or picked
- PART `manifest-event-list-pin` - A fullwidth map pin (a button); data-selected with its row
- PART `manifest-event-list-filters` - The fullwidth filter panel that slides over the list
- WIRING root: `community--manifest-event-list` registers; values variant; actions reapply on turbo:morph-element
- RULE: Each event is a hash of manifest_event_card's options (title, category, venue, neighborhood, city, date_time, price_range, image, vibe_tags, event_signal, organizer_rating, review_count, url) plus coordinates: [lat, lng] for the fullwidth map.
- RULE: list and grid show the first three events; carousel and fullwidth show them all.
- RULE: fullwidth fills its parent's height (at least 600px); the map column shows from the md breakpoint up.
- RULE: The date filter reads date_time's words (tonight, tomorrow, saturday, in 3 days), as the original does.
