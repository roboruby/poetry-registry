# community_lucide_animated_bluetooth_connected - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bluetooth_connected (`lucide_animated_bluetooth_connected`)

Class: Community::LucideAnimatedBluetoothConnected::Component - BEM block `community-lucide_animated_bluetooth_connected`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-bluetooth-connected` - The inline root holding the svg
- PART `lucide-animated-bluetooth-connected-rune` - The rune, which flickers in
- PART `lucide-animated-bluetooth-connected-right` - The right line, which draws in from the rune
- PART `lucide-animated-bluetooth-connected-left` - The left line, which draws in from the rune
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
