# community_manifest_product_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_product_list (`manifest_product_list`)

Class: Community::ManifestProductList::Component - BEM block `community-manifest_product_list`.
- `button_label:` (string) - default "Add to cart" - The picker's button text.
- `columns:` (integer) - one of 3|4, default 4 - The grid's columns from the sm breakpoint, 3 or 4 (it shows that many products).
- `currency:` (string) - default "EUR" - The ISO currency code prices are shown in.
- `products:` (any) - The products: { name:, description:, price:, original_price:, image:, rating:, badge:, in_stock: } hashes.
- `selected_index:` (integer) - The product chosen on first render (list, grid, carousel).
- `variant:` (symbol) - one of list|grid|carousel|picker, default "list" - list, grid, carousel or picker.
- PART `manifest-product-list` - The root, holding one variant's layout
- PART `manifest-product-list-card` - A product card (a button) | states: data-selected, disabled when out of stock
- PART `manifest-product-list-badge` - A card's badge | states: data-discount (it starts with '-')
- PART `manifest-product-list-dot` - A carousel dot | states: data-active
- PART `manifest-product-list-pick` - A picker checkbox (role=checkbox) | states: aria-checked
- PART `manifest-product-list-total` - The picker's footer: selection summary and Add to cart
- WIRING root: `community--manifest-product-list` registers; values currency, products; actions reapply on turbo:morph-element
- WIRING card: `community--manifest-product-list` actions choose on click; targets card
- WIRING motion: `community--manifest-product-list` targets motion
- WIRING dot: `community--manifest-product-list` actions go on click; targets dot
- WIRING track: `community--manifest-product-list` targets track
- WIRING previous: `community--manifest-product-list` actions previous on click; targets previous
- WIRING next: `community--manifest-product-list` actions next on click; targets next
- WIRING pick: `community--manifest-product-list` actions toggle on click; targets pick
- WIRING row: `community--manifest-product-list` actions toggleRow on click
- WIRING pick_cell: `community--manifest-product-list` targets pick
- WIRING all: `community--manifest-product-list` actions toggleAll on click; targets all
- WIRING summary: `community--manifest-product-list` targets summary
- WIRING count: `community--manifest-product-list` targets count
- WIRING total: `community--manifest-product-list` targets total
- WIRING add: `community--manifest-product-list` actions add on click; targets add
- RULE: products: is a list of { name:, description:, price:, original_price:, image:, rating:, badge:, in_stock: } hashes; in_stock: false greys a product out and blocks picking it. With no products: the demo sneakers show.
- RULE: A badge starting with '-' (a discount like '-10%') renders dark; any other badge renders light.
- RULE: list shows the first four products and grid the first columns: (3 or 4); carousel and picker show them all.
- RULE: Picks only dispatch community--manifest-product-list:select ({ index, product }) and :add-to-cart ({ indexes, products }); the host page posts them.
