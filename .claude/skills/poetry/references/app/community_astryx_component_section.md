# community_astryx_component_section - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_section (`astryx_component_section`)

Class: Community::AstryxComponentSection::Component - BEM block `community-astryx_component_section`.
- `dividers:` (any) - default [] - The sides that draw a 1px rule: any of top, bottom, start, end.
- `fills_min_height:` (boolean) - default false - The painted box grows to the height a min-h-* class gives the section.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on every edge: a step of the spacing scale. Unset, the theme's section padding.
- `padding_block:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top and bottom edges, over padding.
- `padding_block_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the bottom edge, over padding_block and padding.
- `padding_block_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the top edge, over padding_block and padding.
- `padding_inline:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on both inline edges, over padding.
- `padding_inline_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline end edge, over padding_inline and padding.
- `padding_inline_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline start edge (left in a left-to-right page), over padding_inline and padding.
- `variant:` (symbol) - one of section|transparent|muted, default "section" - The fill: section is the theme's background, muted its muted wash, transparent none.
- PART `astryx-component-section` - The outer box: the host's classes land here, and it reaches out over its container's padding
- PART `astryx-component-section-container` - The painted box: the fill, the dividers and the padding, which it publishes as --astryx-container-padding-* | states: data-variant=section|transparent|muted (always - the variant)
- RULE: Use a section for a region of a page (a settings group, a form section, a sidebar area); use a card for a discrete item.
- RULE: Start with the default variant; muted calls attention to one region. Rule off same-background sections with dividers: [:bottom].
- RULE: Every padding takes a step of the scale: 0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10. padding: 0 puts content edge to edge.
- RULE: Size the section with classes (w-80, max-w-screen-xl mx-auto, h-64); with a min-h-* class pass fills_min_height: true.
- RULE: Inside an Astryx card or another section it reaches their edges by itself: never cancel their padding with margins.
