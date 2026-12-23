# community_lucide_animated_saudi_riyal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_saudi_riyal (`lucide_animated_saudi_riyal`)

Class: Community::LucideAnimatedSaudiRiyal::Component - BEM block `community-lucide_animated_saudi_riyal`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-saudi-riyal` - The inline root holding the svg
- PART `lucide-animated-saudi-riyal-tick` - The short lower stroke
- PART `lucide-animated-saudi-riyal-hook` - The hooked stem
- PART `lucide-animated-saudi-riyal-stem` - The tall left stem
- PART `lucide-animated-saudi-riyal-slash` - The slanted bar
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
