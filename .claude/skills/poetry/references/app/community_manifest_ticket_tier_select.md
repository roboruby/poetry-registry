# community_manifest_ticket_tier_select - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_ticket_tier_select (`manifest_ticket_tier_select`)

Class: Community::ManifestTicketTierSelect::Component - BEM block `community-manifest_ticket_tier_select`.
- `event:` (any) - default {} - Hash with title, date, currency (ISO code, USD) and image (a URL).
- `selections:` (any) - default {} - Starting quantities as tier index => quantity.
- `show_order_summary:` (boolean) - default true - Shows the order summary beside the tiers.
- `tiers:` (any) - default [] - Hashes with name, price, fee, available, max_per_order, sales_end_date, description.
- PART `manifest-ticket-tier-select` - The card holding the tiers and the order summary
- PART `manifest-ticket-tier-select-tier` - One tier card | states: data-selected=true when its quantity is above zero
- PART `manifest-ticket-tier-select-summary` - The order summary panel
- WIRING root: `community--manifest-ticket-tier-select` registers; values currency
- WIRING tier: `community--manifest-ticket-tier-select` targets tier
- WIRING minus: `community--manifest-ticket-tier-select` actions decrement on click; targets minus
- WIRING plus: `community--manifest-ticket-tier-select` actions increment on click; targets plus
- WIRING qty: `community--manifest-ticket-tier-select` targets qty
- WIRING checkout: `community--manifest-ticket-tier-select` actions checkout on click; targets checkout
- WIRING empty: `community--manifest-ticket-tier-select` targets empty
- WIRING filled: `community--manifest-ticket-tier-select` targets filled
- WIRING lines: `community--manifest-ticket-tier-select` targets lines
- WIRING line_template: `community--manifest-ticket-tier-select` targets lineTemplate
- WIRING subtotal: `community--manifest-ticket-tier-select` targets subtotal
- WIRING fees: `community--manifest-ticket-tier-select` targets fees
- WIRING total: `community--manifest-ticket-tier-select` targets total
- RULE: tiers: is a list of hashes; selections: maps a tier's index to its starting quantity.
- RULE: Each tier is capped at the smaller of max_per_order (10) and available (100).
- RULE: Check out only dispatches community--manifest-ticket-tier-select:checkout with { selections, total }; the host page acts on it.
