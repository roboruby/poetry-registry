# community_lucide_animated_receipt_indian_rupee - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_receipt_indian_rupee (`lucide_animated_receipt_indian_rupee`)

Class: Community::LucideAnimatedReceiptIndianRupee::Component - BEM block `community-lucide_animated_receipt_indian_rupee`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-receipt-indian-rupee` - The inline root holding the svg
- PART `lucide-animated-receipt-indian-rupee-bar-11` - The bar 11 stroke, which draws on half a second later
- PART `lucide-animated-receipt-indian-rupee-bar-7` - The bar 7 stroke, which draws on half a second later
- PART `lucide-animated-receipt-indian-rupee-stroke` - The stroke stroke, which draws on at once
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
