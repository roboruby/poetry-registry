# community_lucide_animated_bluetooth_searching - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_bluetooth_searching (`lucide_animated_bluetooth_searching`)

Class: Community::LucideAnimatedBluetoothSearching::Component - BEM block `community-lucide_animated_bluetooth_searching`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-bluetooth-searching` - The inline root holding the svg
- PART `lucide-animated-bluetooth-searching-rune` - The bluetooth rune, which pulses in opacity
- PART `lucide-animated-bluetooth-searching-arc` - The signal arc, which grows in and out after a short delay
- PART `lucide-animated-bluetooth-searching-dot` - The signal dot, which grows in and out
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
