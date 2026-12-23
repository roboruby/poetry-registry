# community_manifest_order_confirm - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_order_confirm (`manifest_order_confirm`)

Class: Community::ManifestOrderConfirm::Component - BEM block `community-manifest_order_confirm`.
- `confirm_url:` (string) - Where Confirm order goes.
- `currency:` (string) - default "USD" - Currency code used to format the price.
- `delivery_address:` (string) - Delivery address.
- `delivery_date:` (string) - Expected delivery date, as text.
- `free_shipping:` (boolean) - default true - Whether to show the Free shipping note.
- `loading:` (boolean) - default false - Shows the Confirming... state on the button.
- `price:` (decimal) - Total price.
- `product_image:` (string) - URL of the product image.
- `product_name:` (string) - Name of the product.
- `product_variant:` (string) - Variant such as color or size.
- `quantity:` (integer) - default 1 - Quantity ordered.
- PART `manifest-order-confirm` - The card
- PART `manifest-order-confirm-product` - The product row
- PART `manifest-order-confirm-delivery` - The delivery row with the confirm button
- RULE: confirm_url: is the address the original's onConfirm callback becomes; without it the button is inert.
