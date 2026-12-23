# community_astryx_component_center - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_center (`astryx_component_center`)

Class: Community::AstryxComponentCenter::Component - BEM block `community-astryx_component_center`.
- `axis:` (symbol) - one of both|horizontal|vertical, default "both" - both centres on the two axes; horizontal centres along the main axis, vertical along the cross axis.
- `as:` (symbol) - default "div" - The element it renders as: section, span, ...
- `inline:` (boolean) - default false - Renders inline-flex, for centring inside a line of text.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on every edge: a step of the spacing scale.
- `padding_block:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top and bottom edges, over padding.
- `padding_block_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the bottom edge, over padding_block and padding.
- `padding_block_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top edge, over padding_block and padding.
- `padding_inline:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on both inline edges, over padding.
- `padding_inline_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline end edge, over padding_inline and padding.
- `padding_inline_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding.
- PART `astryx-component-center` - The flex box: its content is centred in it | states: data-axis=both|horizontal|vertical (always - the axis)
- RULE: axis: is :both (the default), :horizontal or :vertical; the single-axis names follow the flex main and cross axes.
- RULE: Size the box with classes (w-full, h-60, max-w-md, min-h-64): it takes no width or height option.
- RULE: Padding takes a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10.
