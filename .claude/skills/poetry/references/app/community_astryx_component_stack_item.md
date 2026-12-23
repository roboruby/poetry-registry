# community_astryx_component_stack_item - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_stack_item (`astryx_component_stack_item`)

Class: Community::AstryxComponentStackItem::Component - BEM block `community-astryx_component_stack_item`.
- `size:` (symbol) - one of static|fill, default "static" - static keeps the item's own size; fill grows to take the space the other items leave.
- `as:` (symbol) - default "div" - The element it renders as: section, li, ul, span, ...
- `cross_align_self:` (symbol) - one of start|center|end|stretch - This item's cross-axis alignment over the stack's: start, center, end or stretch.
- `label:` (string) - Names the item: the scroll region's name while it overflows ("Content" otherwise) or the element's aria-label.
- `role:` (string) - A role, kept as given and named only by label:.
- `scrollable:` (boolean) - default false - Scrolls what overflows (overflow: auto).
- PART `astryx-component-stack-item` - The item: a flex child that sizes, aligns and scrolls itself | states: data-size=static|fill (always - the size); data-cross-align-self=start|center|end|stretch (set when cross_align_self: is); data-scrollable (set when scrollable: - overflow: auto)
- WIRING root (if region?): `community--astryx-component-stack-item` registers; values label, group; actions morphed on turbo:morph-element
- RULE: Wrap a stack's child in astryx_component_stack_item only when it needs size: :fill, cross_align_self: or scrollable:; stack children work without it.
- RULE: size: :fill is the child that takes the leftover space; give a scroll region size: :fill and scrollable: true inside a stack with a set height.
- RULE: A scrollable item whose content holds nothing focusable is reached by keyboard on its own; give label: to name it.
