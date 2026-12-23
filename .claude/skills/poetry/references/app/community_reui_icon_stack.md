# community_reui_icon_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_icon_stack (`reui_icon_stack`)

Class: Community::ReuiIconStack::Component - BEM block `community-reui_icon_stack`.
- PART `reui-icon-stack` - The root: the stack's box, positioning the content over the front sheet
- PART `reui-icon-stack-layer` - One face of a sheet, filled with the page background and outlined in the text colour
- PART `reui-icon-stack-content` - The block, centred over the front sheet, skewed to lie on it
- RULE: The block is the content drawn over the front sheet, usually a poetry_icon with a size- class; without a block only the stack is drawn.
- RULE: Colour comes from a text class in class: (text-primary); size from h- and w- classes (h-28 w-24).
- RULE: Move the content with [--icon-stack-content-x:65%] and [--icon-stack-content-y:52%] in class:.
- RULE: The stack is decorative (aria-hidden): put the meaning in the text beside it.
