# community_manifest_event_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_event_card (`manifest_event_card`)

Class: Community::ManifestEventCard::Component - BEM block `community-manifest_event_card`.
- `category:` (string) - The category label.
- `city:` (string) - The city, shown before the venue in the horizontal layout.
- `date_time:` (string) - The date and time, as text.
- `event_signal:` (string) - The signal badge key.
- `image:` (string) - The cover image address.
- `neighborhood:` (string) - The neighborhood, shown after the venue.
- `organizer_rating:` (float) - The organizer's rating.
- `price_range:` (string) - The price, as text.
- `review_count:` (integer) - How many reviews the rating has (default layout).
- `show_rating:` (boolean) - default true - Whether to show the organizer rating.
- `show_signal:` (boolean) - default true - Whether to show the signal badge.
- `show_tags:` (boolean) - default true - Whether to show vibe tags.
- `title:` (string) - The event's title.
- `url:` (string) - Where the card goes when pressed.
- `variant:` (string) - default "default" - The card layout.
- `venue:` (string) - The venue name.
- `vibe_tags:` (any) - default [] - A list of vibe tag strings.
- PART `manifest-event-card` - The card
- PART `manifest-event-card-signal` - The signal badge
- RULE: url: replaces the original's onClick; with it the whole card is an anchor, without it a plain div.
- RULE: event_signal: is one of going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended, postponed.
