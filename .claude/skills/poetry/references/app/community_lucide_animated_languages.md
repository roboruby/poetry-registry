# community_lucide_animated_languages - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_languages (`lucide_animated_languages`)

Class: Community::LucideAnimatedLanguages::Component - BEM block `community-lucide_animated_languages`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-languages` - The inline root holding the svg
- PART `lucide-animated-languages-cross` - The crossing stroke of the left glyph, delayed 0.3s
- PART `lucide-animated-languages-slash` - The diagonal of the left glyph, delayed 0.2s
- PART `lucide-animated-languages-bar` - The top bar of the left glyph, delayed 0.1s
- PART `lucide-animated-languages-tick` - The small tick above the bar, which starts at once
- PART `lucide-animated-languages-a` - The A of the right glyph, delayed 0.3s
- PART `lucide-animated-languages-a-bar` - The crossbar of the A, delayed 0.3s
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
