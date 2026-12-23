# community_astryx_component_h_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_h_stack (`astryx_component_h_stack`)

Class: Community::AstryxComponentHStack::Component - BEM block `community-astryx_component_h_stack`.
- `align:` (symbol) - one of start|center|end|stretch - Cross-axis alias, the same as v_align; v_align wins.
- `as:` (symbol) - default "div" - The element it renders as: section, ul, nav, ...
- `gap:` (float) - The space between children: a step of the spacing scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10).
- `h_align:` (symbol) - one of start|center|end|between|around|evenly - Horizontal alignment: the main axis (start, center, end, between, around, evenly).
- `justify:` (symbol) - one of start|center|end|between|around|evenly - Main-axis alias, the same as h_align; h_align wins.
- `padding:` (float) - Padding on every edge: a step of the spacing scale.
- `padding_block:` (float) - Padding on the top and bottom edges, over padding.
- `padding_block_end:` (float) - Padding on the bottom edge, over padding_block and padding.
- `padding_block_start:` (float) - Padding on the top edge, over padding_block and padding.
- `padding_inline:` (float) - Padding on both inline edges, over padding.
- `padding_inline_end:` (float) - Padding on the inline end edge, over padding_inline and padding.
- `padding_inline_start:` (float) - Padding on the inline start edge, over padding_inline and padding.
- `scrollable:` (boolean) - default false - Scrolls what overflows (overflow: auto).
- `v_align:` (symbol) - one of start|center|end|stretch - Vertical alignment: the cross axis (start, center, end, stretch).
- `wrap:` (symbol) - Whether children wrap onto more lines: wrap or wrap_reverse; unset is nowrap.
- PART `astryx-component-h-stack` - The flex container: the stack, direction fixed to horizontal | states: data-direction=horizontal (always - horizontal); data-gap (set when gap: is: the step, as written on the scale); data-wrap=nowrap|wrap|wrap-reverse (set when wrap: is)
- RULE: Use it for items side by side; it is the stack with its direction fixed, so give it no direction:.
- RULE: Space children with gap:, a step of the scale (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10), never margins on the children.
- RULE: Size it with classes (w-full, max-w-md): it takes no width or height option.
