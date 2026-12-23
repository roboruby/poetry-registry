# community_cult_ui_edge_blur - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_edge_blur (`cult_ui_edge_blur`)

Class: Community::CultUiEdgeBlur::Component - BEM block `community-cult_ui_edge_blur`.
- `height:` (integer) - default 75 - Height of the blurred band, in pixels.
- `position:` (string) - default "bottom" - Edge it sits on: bottom or top.
- PART `cult-ui-edge-blur` - The pointer-transparent overlay
- PART `cult-ui-edge-blur-layer` - One masked backdrop-blur layer
- RULE: The root is fixed to the screen's edge; put it in a transform-gpu (or otherwise transformed) box to keep it inside that box.
- RULE: Place it after the content it blurs, and give that content room under the edge.
