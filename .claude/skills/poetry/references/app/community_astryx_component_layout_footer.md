# community_astryx_component_layout_footer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_layout_footer (`astryx_component_layout_footer`)

Class: Community::AstryxComponentLayoutFooter::Component - BEM block `community-astryx_component_layout_footer`.
- `divider:` (any) - one of true|false - Whether the rule along the top edge is drawn. Unset, it follows the nearest layout around that sets default_has_dividers:, else none.
- `height:` (any) - The footer's height: a number of pixels or a CSS length (3rem).
- `label:` (string) - The landmark's accessible name (aria-label), with role:.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The padding on every edge, a step of the spacing scale; it replaces the layout's inset, 0 is full bleed.
- PART `astryx-component-layout-footer` - The outer shell: the host's classes, role: and label: land here; it keeps the height and draws the rule | states: data-divider=true (the rule is drawn - divider: true, or unset under a layout whose default is true); data-astryx-component-layout-footer-height (set with height: - the name its <style> block is scoped to)
- PART `astryx-component-layout-footer-inner` - The inner box: it holds the content, applies the padding, holds to the layout's content width, and publishes --astryx-container-padding-*
- RULE: Put it in a layout's footer region (layout.with_footer); it pads itself with the layout's inset, so give its content no padding of its own.
- RULE: divider: true draws the rule above it; leave it unset to follow the layout's default_has_dividers:.
- RULE: padding: 0 for content that pads itself.
- RULE: role: "contentinfo" only for the site-wide footer, never in a nested layout; label: names the landmark.
