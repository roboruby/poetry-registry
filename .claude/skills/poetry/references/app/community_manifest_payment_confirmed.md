# community_manifest_payment_confirmed - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_payment_confirmed (`manifest_payment_confirmed`)

Class: Community::ManifestPaymentConfirmed::Component - BEM block `community-manifest_payment_confirmed`.
- `currency:` (string) - default "EUR" - The currency code the price is formatted in.
- `delivery_date:` (string) - The expected delivery date, as text.
- `order_id:` (string) - The order reference shown in the header.
- `price:` (decimal) - The total paid.
- `product_description:` (string) - Variant details, shown in the default variant only.
- `product_image:` (string) - The product image address.
- `product_name:` (string) - The purchased product's name.
- `track_url:` (string) - Where Track order goes.
- `variant:` (string) - default "default" - default is the detailed card, compressed the compact row.
- PART `manifest-payment-confirmed` - The card
- RULE: track_url: is the address the original's onTrackOrder callback becomes; without it the button renders inert.
