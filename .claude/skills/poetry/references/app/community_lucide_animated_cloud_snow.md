# community_lucide_animated_cloud_snow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_cloud_snow (`lucide_animated_cloud_snow`)

Class: Community::LucideAnimatedCloudSnow::Component - BEM block `community-lucide_animated_cloud_snow`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-cloud-snow` - The inline root holding the svg
- PART `lucide-animated-cloud-snow-flake-1` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- PART `lucide-animated-cloud-snow-flake-2` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- PART `lucide-animated-cloud-snow-flake-3` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- PART `lucide-animated-cloud-snow-flake-4` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- PART `lucide-animated-cloud-snow-flake-5` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- PART `lucide-animated-cloud-snow-flake-6` - A snowflake dot, which fades to 30% and back in a loop, each one 0.3s after the last
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
