# community_astryx_component_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_stack (`astryx_component_stack`)

Class: Community::AstryxComponentStack::Component - BEM block `community-astryx_component_stack`.
- `direction:` (symbol) - one of vertical|horizontal, default "vertical" - vertical stacks top to bottom; horizontal runs along the inline axis, right to left in a right-to-left page.
- `wrap:` (symbol) - one of nowrap|wrap|wrap_reverse - Whether children wrap onto more lines; unset is the browser's nowrap.
- `align:` (symbol) - one of start|center|end|stretch - Cross-axis alignment, align-items, whichever the direction; h_align or v_align on that axis wins.
- `as:` (symbol) - default "div" - The element it renders as: section, ul, nav, ...
- `gap:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The space between children: a step of the spacing scale.
- `h_align:` (symbol) - one of start|center|end|between|around|evenly|stretch - Horizontal alignment: justify-content in a row (start, center, end, between, around, evenly), align-items in a column (start, center, end, stretch).
- `justify:` (symbol) - one of start|center|end|between|around|evenly - Main-axis alignment, justify-content, whichever the direction; h_align or v_align on that axis wins.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on every edge: a step of the spacing scale.
- `padding_block:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top and bottom edges, over padding.
- `padding_block_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the bottom edge, over padding_block and padding.
- `padding_block_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top edge, over padding_block and padding.
- `padding_inline:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on both inline edges, over padding.
- `padding_inline_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline end edge, over padding_inline and padding.
- `padding_inline_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding.
- `scrollable:` (boolean) - default false - Scrolls what overflows (overflow: auto).
- `v_align:` (symbol) - one of start|center|end|between|around|evenly|stretch - Vertical alignment: align-items in a row (start, center, end, stretch), justify-content in a column (start, center, end, between, around, evenly).
- PART `astryx-component-stack` - The flex container: its children are the stack's items | states: data-direction=vertical|horizontal (always - the direction); data-gap (set when gap: is: the step, as written on the scale (0.5, 2)); data-wrap=nowrap|wrap|wrap-reverse (set when wrap: is)
- RULE: Space children with gap:, never margins on the children; gap and every padding take a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10.
- RULE: direction: is :vertical (the default) or :horizontal. h_align and v_align follow the screen; justify (main axis) and align (cross axis) follow the direction.
- RULE: Size the stack with classes (w-full, max-w-md, min-h-64): it takes no width or height option.
- RULE: A scrollable: stack whose content holds nothing focusable takes tabindex: 0, role: "region" and an aria label, so the keyboard reaches it.
