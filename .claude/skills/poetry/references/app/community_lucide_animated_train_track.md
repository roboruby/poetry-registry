# community_lucide_animated_train_track - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_lucide_animated_train_track (`lucide_animated_train_track`)

Class: Community::LucideAnimatedTrainTrack::Component - BEM block `community-lucide_animated_train_track`.
- `size:` (integer) - default 28 - Width and height in px.
- `stroke_width:` (float) - default 2.0 - The stroke width in viewBox units.
- `trigger:` (symbol) - default "self" - :self animates on the icon's own hover; :host while a data-lucide-animated-host ancestor is hovered or focused.
- PART `lucide-animated-train-track` - The inline root holding the svg
- PART `lucide-animated-train-track-tie-1` - The tie 1, which animates on hover
- PART `lucide-animated-train-track-tie-2` - The tie 2, which animates on hover
- PART `lucide-animated-train-track-tie-3` - The tie 3, which animates on hover
- PART `lucide-animated-train-track-tie-4` - The tie 4, which animates on hover
- PART `lucide-animated-train-track-tie-5` - The tie 5, which animates on hover
- RULE: The icon is decorative: label the link or button around it.
- RULE: trigger: :host animates while the nearest data-lucide-animated-host ancestor is hovered or focused.
