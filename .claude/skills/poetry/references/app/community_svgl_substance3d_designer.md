# community_svgl_substance3d_designer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_svgl_substance3d_designer (`svgl_substance_3d_designer`)

Class: Community::SvglSubstance3dDesigner::Component - BEM block `community-svgl_substance3d_designer`.
- `decorative:` (boolean) - default false - Hidden from assistive technology, for a logo beside its own name.
- `label:` (string) - default "Substance 3D Designer" - The accessible name.
- `size:` (integer) - default 40 - Height in px; the width follows the logo's proportions.
- PART `svgl-substance3d-designer` - The inline root: an image named by label:
- PART `svgl-substance3d-designer-logo` - The logo, one drawing for light and dark backgrounds
- RULE: size: is the height in px; the width follows the logo's proportions.
- RULE: It is an image named by label:; pass decorative: true when the logo sits beside its own name.
