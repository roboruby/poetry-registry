# community_lucide_animated_japanese_yen - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_japanese_yen (`lucide_animated_japanese_yen`)

Class: Community::LucideAnimatedJapaneseYen::Component - BEM block `community-lucide_animated_japanese_yen`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-japanese-yen` - The inline root holding the svg
- PART `lucide-animated-japanese-yen-stroke` - The Y strokes, which draw in
- PART `lucide-animated-japanese-yen-bar-top` - The upper bar, which draws across after a pause
- PART `lucide-animated-japanese-yen-bar-bottom` - The lower bar, which draws across after a pause
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
