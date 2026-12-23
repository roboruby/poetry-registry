# community_magicui_pointer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_pointer (`magicui_pointer`)

Class: Community::MagicuiPointer::Component - BEM block `community-magicui_pointer`.
- PART `magicui-pointer` - The fixed, click-through pointer that follows the mouse | states: data-active (the mouse is over the parent)
- WIRING root: `community--magicui-pointer` registers
- RULE: Place it as the last child of the element it covers; that parent loses its system cursor.
- RULE: The pointer is decoration (aria-hidden): never put information or controls in it.
- RULE: class: on the pointer recolours the default arrow, text-chart-1 for example.
