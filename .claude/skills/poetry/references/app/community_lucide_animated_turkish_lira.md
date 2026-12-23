# community_lucide_animated_turkish_lira - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_turkish_lira (`lucide_animated_turkish_lira`)

Class: Community::LucideAnimatedTurkishLira::Component - BEM block `community-lucide_animated_turkish_lira`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-turkish-lira` - The inline root holding the svg
- PART `lucide-animated-turkish-lira-main` - The main stroke, which draws in
- PART `lucide-animated-turkish-lira-bar-1` - The upper bar, which draws in after the main stroke
- PART `lucide-animated-turkish-lira-bar-2` - The lower bar, which draws in after the main stroke
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
