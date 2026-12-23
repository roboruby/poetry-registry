# community_magicui_smooth_cursor - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_smooth_cursor (`magicui_smooth_cursor`)

Class: Community::MagicuiSmoothCursor::Component - BEM block `community-magicui_smooth_cursor`.
- PART `magicui-smooth-cursor` - The fixed, click-through cursor that springs after the mouse | states: data-active (a mouse has moved on the page)
- WIRING root: `community--magicui-smooth-cursor` registers
- RULE: Render it once per page (a layout is a good home); it replaces the cursor over the whole page.
- RULE: The cursor is decoration (aria-hidden): never put information or controls in it.
- RULE: class: on the cursor recolours the default arrowhead, text-chart-1 for example.
