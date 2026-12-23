# community_lucide_animated_receipt_japanese_yen - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_receipt_japanese_yen (`lucide_animated_receipt_japanese_yen`)

Class: Community::LucideAnimatedReceiptJapaneseYen::Component - BEM block `community-lucide_animated_receipt_japanese_yen`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-receipt-japanese-yen` - The inline root holding the svg
- PART `lucide-animated-receipt-japanese-yen-arm-right` - The arm right stroke, which draws on at once
- PART `lucide-animated-receipt-japanese-yen-bar-11` - The bar 11 stroke, which draws on half a second later
- PART `lucide-animated-receipt-japanese-yen-bar-15` - The bar 15 stroke, which draws on half a second later
- PART `lucide-animated-receipt-japanese-yen-arm-left` - The arm left stroke, which draws on at once
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
