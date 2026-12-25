# community_manifest_event_shared - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_event_shared (`manifest_event_shared`)

Class: Community::ManifestEventShared::Component - BEM block `community-manifest_event_shared`.
- `piece:` (symbol) - one of signal_badge|map_placeholder, default "signal_badge" - Which shared piece: :signal_badge or :map_placeholder.
- `signal:` (string) - one of going-fast|popular|just-added|sales-end-soon|few-tickets-left|canceled|ended|postponed - The event signal the badge shows: going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended or postponed.
- PART `manifest-event-shared` - The root: the signal pill (a span) or the placeholder panel (a div) | states: data-signal=going-fast|popular|just-added|sales-end-soon|few-tickets-left|canceled|ended|postponed (on the badge - the resolved signal); data-tone=warning|popular|info|destructive|muted (on the badge - the signal's token, or popular for the mix)
- PART `manifest-event-shared-label` - The placeholder's caption
- RULE: signal: is one of going-fast, popular, just-added, sales-end-soon, few-tickets-left, canceled, ended, postponed (a symbol with underscores works too).
- RULE: piece: :map_placeholder fills its parent, so give the parent a height.
- RULE: Draw maps with mapcn_map; Component.format_number(n) groups digits with commas.
