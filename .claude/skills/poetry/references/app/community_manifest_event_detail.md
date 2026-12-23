# community_manifest_event_detail - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_event_detail (`manifest_event_detail`)

Class: Community::ManifestEventDetail::Component - BEM block `community-manifest_event_detail`.
- `back_url:` (string) - Where the back button goes; no back button without it.
- `event:` (any) - default {} - The event, a hash in the original's EventDetails shape.
- `show_ai_match:` (boolean) - default true - Whether to show the 'Why this matches your vibe' note.
- `show_map:` (boolean) - default true - Whether to draw the venue on a map.
- `styles:` (any) - default {} - { light:, dark: } MapLibre style URLs for the map; OpenFreeMap by default.
- `tickets_url:` (string) - Where Get tickets goes; without it the buttons dispatch get-tickets.
- PART `manifest-event-detail` - The root: a column up to 32rem wide
- PART `manifest-event-detail-image` - A carousel image; all but the current one are hidden
- PART `manifest-event-detail-save` - The save button; data-saved and aria-pressed when saved
- PART `manifest-event-detail-marker` - The venue's label pinned on the map
- WIRING root: `community--manifest-event-detail` registers; actions reapply on turbo:morph-element
- RULE: event: is a hash in the original's EventDetails shape; snake_case or the original's camelCase keys both work (venue_details: { name:, address:, city:, coordinates: { lat:, lng: } }, organizer: { name:, image:, rating:, ... }).
- RULE: start_date_time:/end_date_time: are Times or ISO strings, shown as Today, Tomorrow or 'Nov 10' with the times, in Time.zone.
- RULE: tickets_url: makes Get tickets links; without it they dispatch community--manifest-event-detail:get-tickets. back_url: adds the back button. share, save ({ saved }), follow and contact are events on the root.
