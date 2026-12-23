# community_astryx_component_layout_content - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_layout_content (`astryx_component_layout_content`)

Class: Community::AstryxComponentLayoutContent::Component - BEM block `community-astryx_component_layout_content`.
- `label:` (string) - Names the landmark when role: is given, and the scroll region while it overflows ("Content" otherwise).
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The inset on every edge, a step of the spacing scale (0 is edge to edge). Unset, each edge follows the regions around it.
- `role:` (string) - A landmark role (main for the page's primary content); kept as given, named only by label:.
- `scrollable:` (boolean) - default true - Scrolls what overflows (overflow: auto); false clips it, for a layout that grows with its content.
- PART `astryx-component-layout-content` - The region: fills the content area, pads and scrolls what it holds | states: data-padding=0|0.5|1|1.5|2|3|4|5|6|8|10 (padding: is given - the step); data-scrollable (set when scrollable: (the default) - overflow: auto)
- WIRING root (if scrolls?): `community--astryx-component-layout-content` registers; values label, group; actions morphed on turbo:morph-element
- RULE: Put the content part straight in an astryx_component_layout's block (the content region); its padding and scroll follow the regions around it.
- RULE: It pads and scrolls what it holds: never add padding or overflow to its children. padding: 0 lets a table or a muted section reach its edges.
- RULE: role: "main" only for the page's primary content, never in a nested layout; give it label: when the page has another landmark of that role.
- RULE: scrollable: false lets the page scroll instead (a layout with height: :auto, a sticky child).
