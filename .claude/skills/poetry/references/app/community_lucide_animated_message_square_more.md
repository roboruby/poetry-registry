# community_lucide_animated_message_square_more - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_message_square_more (`lucide_animated_message_square_more`)

Class: Community::LucideAnimatedMessageSquareMore::Component - BEM block `community-lucide_animated_message_square_more`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-message-square-more` - The inline root holding the svg
- PART `lucide-animated-message-square-more-dot-1` - A dot that fades
- PART `lucide-animated-message-square-more-dot-2` - A dot that fades
- PART `lucide-animated-message-square-more-dot-3` - A dot that fades
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
