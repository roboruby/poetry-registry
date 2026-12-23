# community_creative_tim_software_purchase_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_creative_tim_software_purchase_card (`creative_tim_software_purchase_card`)

Class: Community::CreativeTimSoftwarePurchaseCard::Component - BEM block `community-creative_tim_software_purchase_card`.
- `approve_method:` (symbol) - one of post|patch|put|delete, default "post" - The method Approve submits with: post, patch, put or delete.
- `approve_url:` (string) - Where Approve submits; a plain button without it.
- `discard_method:` (symbol) - one of post|patch|put|delete, default "post" - The method Discard submits with: post, patch, put or delete.
- `discard_url:` (string) - Where Discard submits; a plain button without it.
- `price:` (string) - default "$2,500" - The cost as it should read, currency included.
- `pricing_type:` (string) - one of per-seat|flat-rate|usage-based, default "per-seat" - per-seat, flat-rate or usage-based; shown in the badge and its own row.
- `seats:` (integer) - default 50 - The number of users the purchase covers.
- `software_name:` (string) - default "Enterprise Cloud Suite" - The software being bought, as the card's title.
- `start_date:` (date) - default "2025-01-15", required - When the subscription starts: a Date or an ISO 8601 string, shown as January 15, 2025.
- PART `creative-tim-software-purchase-card` - The root, as wide as the card (max-w-md)
- PART `creative-tim-software-purchase-card-row` - One detail row: a muted icon beside a label over its value
- RULE: pricing_type: is per-seat, flat-rate or usage-based; per-seat labels the price Monthly Cost, the others Price.
- RULE: price: is shown as given: format the currency before passing it.
- RULE: approve_url: and discard_url: make each button submit a form (POST, or approve_method: / discard_method:); without them the buttons are plain buttons.
