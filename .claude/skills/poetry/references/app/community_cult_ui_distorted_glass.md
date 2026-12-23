# community_cult_ui_distorted_glass - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_distorted_glass (`cult_ui_distorted_glass`)

Class: Community::CultUiDistortedGlass::Component - BEM block `community-cult_ui_distorted_glass`.
- PART `cult-ui-distorted-glass` - The band's box, hidden below 1280 px; its size and place come from class:
- PART `cult-ui-distorted-glass-layer` - The rounded, bordered layer over the box that lets the pointer through
- PART `cult-ui-distorted-glass-glass` - The white dotted glass the noise filter displaces
- PART `cult-ui-distorted-glass-filter` - The hidden SVG that holds the noise filter
- RULE: Decoration over content that scrolls beneath it: place it with class: (absolute inset-x-0 top-0, a height such as h-48); it ignores the pointer, so what is under it stays usable.
- RULE: It is hidden below 1280 px by default, as the original is; add block to class: to show it at every width.
