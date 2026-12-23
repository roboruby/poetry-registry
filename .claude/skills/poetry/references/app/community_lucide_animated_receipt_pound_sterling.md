# community_lucide_animated_receipt_pound_sterling - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_receipt_pound_sterling (`lucide_animated_receipt_pound_sterling`)

Class: Community::LucideAnimatedReceiptPoundSterling::Component - BEM block `community-lucide_animated_receipt_pound_sterling`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-receipt-pound-sterling` - The inline root holding the svg
- PART `lucide-animated-receipt-pound-sterling-stem` - The stem stroke, which draws on at once
- PART `lucide-animated-receipt-pound-sterling-bar-13` - The bar 13 stroke, which draws on half a second later
- PART `lucide-animated-receipt-pound-sterling-bar-17` - The bar 17 stroke, which draws on half a second later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
