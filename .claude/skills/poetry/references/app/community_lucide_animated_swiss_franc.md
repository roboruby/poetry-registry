# community_lucide_animated_swiss_franc - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_swiss_franc (`lucide_animated_swiss_franc`)

Class: Community::LucideAnimatedSwissFranc::Component - BEM block `community-lucide_animated_swiss_franc`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-swiss-franc` - The inline root holding the svg
- PART `lucide-animated-swiss-franc-main` - The main stem and top, which draws on at once
- PART `lucide-animated-swiss-franc-bar-16` - The lower bar, which draws on half a second later
- PART `lucide-animated-swiss-franc-bar-9-5` - The upper bar, which draws on half a second later
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
