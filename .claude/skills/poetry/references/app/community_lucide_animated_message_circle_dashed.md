# community_lucide_animated_message_circle_dashed - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_message_circle_dashed (`lucide_animated_message_circle_dashed`)

Class: Community::LucideAnimatedMessageCircleDashed::Component - BEM block `community-lucide_animated_message_circle_dashed`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-message-circle-dashed` - The inline root holding the svg
- PART `lucide-animated-message-circle-dashed-dash-1` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-2` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-3` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-4` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-5` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-6` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-7` - A dash that fades
- PART `lucide-animated-message-circle-dashed-dash-8` - A dash that fades
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
