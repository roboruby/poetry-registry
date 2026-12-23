# community_manifest_event_confirmation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_event_confirmation (`manifest_event_confirmation`)

Class: Community::ManifestEventConfirmation::Component - BEM block `community-manifest_event_confirmation`.
- `event_date:` (string) - The date and time, as text.
- `event_location:` (string) - The event's location.
- `event_title:` (string) - The event's title.
- `follow_url:` (string) - Where Follow goes.
- `order_number:` (string) - The order or confirmation number.
- `organizer:` (any) - The organizer as { name:, image: }; image is optional.
- `recipient_email:` (string) - Where the tickets were sent.
- `share_urls:` (any) - default {} - Share addresses keyed facebook, messenger, twitter, email.
- `ticket_count:` (integer) - default 1 - How many tickets were bought.
- `view_tickets_url:` (string) - Where Take me to my tickets goes.
- PART `manifest-event-confirmation` - The card
- PART `manifest-event-confirmation-details` - The event title and the ticket, date and location columns
- PART `manifest-event-confirmation-organizer` - The organizer follow card
- PART `manifest-event-confirmation-share` - The row of share buttons
- RULE: view_tickets_url:, follow_url: and share_urls: (keys facebook, messenger, twitter, email) are the addresses the original's callbacks become.
