# community_lucide_animated_zap_off - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_zap_off (`lucide_animated_zap_off`)

Class: Community::LucideAnimatedZapOff::Component - BEM block `community-lucide_animated_zap_off`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-zap-off` - The inline root holding the svg
- PART `lucide-animated-zap-off-bolt-top` - The top piece of the bolt, which draws in
- PART `lucide-animated-zap-off-bolt-right` - The right piece of the bolt, which draws in
- PART `lucide-animated-zap-off-bolt-bottom` - The bottom piece of the bolt, which draws in
- PART `lucide-animated-zap-off-slash` - The slash, which draws in
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
