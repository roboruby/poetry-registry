# community_lucide_animated_radio_tower - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_radio_tower (`lucide_animated_radio_tower`)

Class: Community::LucideAnimatedRadioTower::Component - BEM block `community-lucide_animated_radio_tower`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-radio-tower` - The inline root holding the svg
- PART `lucide-animated-radio-tower-arc-1` - An arc that fades out and springs back
- PART `lucide-animated-radio-tower-arc-2` - An arc that fades out and springs back
- PART `lucide-animated-radio-tower-arc-3` - An arc that fades out and springs back
- PART `lucide-animated-radio-tower-arc-4` - An arc that fades out and springs back
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
