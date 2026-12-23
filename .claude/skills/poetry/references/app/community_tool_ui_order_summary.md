# community_tool_ui_order_summary - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_order_summary (`tool_ui_order_summary`)

Class: Community::ToolUiOrderSummary::Component - BEM block `community-tool_ui_order_summary`.
- `choice:` (any) - { order_id:, confirmed_at: } renders the receipt.
- `id:` (string) - required - A stable id for the card.
- `items:` (any) - default [] - Items as { id:, name:, unit_price: } hashes, with optional description:, image_url:, quantity:.
- `pricing:` (any) - Pricing as a hash: subtotal:, total:, optional tax:, tax_label:, shipping:, discount:, discount_label:, currency:.
- `title:` (string) - default "Order Summary" - The heading.
- PART `tool-ui-order-summary` - The article holding the card
- PART `tool-ui-order-summary-card` - The bordered card
- RULE: items: is a list of { id:, name:, unit_price: } hashes with optional description:, image_url:, quantity:; pricing: is a hash with subtotal: and total:.
- RULE: choice: { order_id:, confirmed_at: } renders the receipt; leave it out for the summary.
