# community_astryx_component_layout_panel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_layout_panel (`astryx_component_layout_panel`)

Class: Community::AstryxComponentLayoutPanel::Component - BEM block `community-astryx_component_layout_panel`.
- `divider:` (boolean) - default false - Draws a 1px rule on the edge facing the content (a start panel's end, an end panel's start). Without it, and without padding:, the panel and the content share one gap.
- `label:` (string) - Names the landmark when role: is given, and the scroll region while it overflows ("Content" otherwise).
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The inset on every edge, a step of the spacing scale (0 is edge to edge). Unset, each edge follows the layout around it.
- `role:` (string) - A landmark role (navigation, complementary); kept as given, named only by label:.
- `scrollable:` (boolean) - default true - Scrolls what overflows (overflow: auto); false clips it, for a layout that grows with its content.
- `width:` (any) - The panel's width: a number of pixels or a CSS length (12rem). 0 zeroes the inline padding and clips.
- PART `astryx-component-layout-panel` - The panel: keeps its width, pads and scrolls what it holds | states: data-divider (set with divider: - the rule on the content-facing edge); data-padding=0|0.5|1|1.5|2|3|4|5|6|8|10 (padding: is given - the step); data-scrollable (set when scrollable: (the default) - overflow: auto); data-zero-width (set when width: is 0 - no inline padding, content clipped); data-astryx-component-layout-panel-width (set with width: - the name its <style> block is scoped to)
- WIRING root (if scrolls?): `community--astryx-component-layout-panel` registers; values label, group; actions morphed on turbo:morph-element
- RULE: Put the panel in an astryx_component_layout's with_start or with_end: its side, padding and rule follow the layout around it.
- RULE: It pads and scrolls what it holds: never add padding or overflow to its children. padding: 0 lets a list or a table reach its edges.
- RULE: Give it a width: (140, "12rem"); without one it is as wide as its content.
- RULE: role: "navigation" or "complementary" only for a top-level layout's panel, never in a nested layout; give it label: when the page has another landmark of that role.
- RULE: divider: true rules it off from the content; without it the panel and the content share one gap.
