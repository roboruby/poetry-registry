# community_astryx_component_scrollable_area - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_scrollable_area (`astryx_component_scrollable_area`)

Class: Community::AstryxComponentScrollableArea::Component - BEM block `community-astryx_component_scrollable_area`.
- `axis:` (symbol) - one of block|inline|both, default "block" - The logical axis or axes where scrolling is allowed: block, inline or both.
- `full_bleed:` (boolean) - default false - Lets the viewport escape the padding of the container around it.
- `height:` (any) - The viewport's height: a number is pixels, a string is a length.
- `label:` (string) - required - The accessible name of the viewport: what a keyboard user will scroll. Required.
- `max_width:` (any) - The viewport's maximum width.
- `min_height:` (any) - The viewport's minimum height.
- `overscroll:` (symbol) - one of allow|contain, default "allow" - allow, or contain to stop a gesture at an edge of an axis that scrolls.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10, default 0 - Content padding on every edge: a step of the spacing scale.
- `padding_block:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on both block edges, over padding.
- `padding_block_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the block end edge, over the broader values.
- `padding_block_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the block start edge, over the broader values.
- `padding_inline:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on both inline edges, over padding.
- `padding_inline_end:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline end edge, over the broader values.
- `padding_inline_start:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - Padding on the inline start edge, over the broader values.
- `role:` (symbol) - one of group|region, default "group" - group, or region for an area that belongs in landmark navigation.
- `sticky_containment:` (symbol) - one of when_scrollable|always, default "when_scrollable" - when_scrollable: a fitting viewport clips and passes sticky ownership outward; always: it stays the sticky boundary.
- `width:` (any) - The viewport's width: a number is pixels, a string is a length ("50%").
- PART `astryx-component-scrollable-area` - The viewport: the native scroll container, named by label:, a keyboard stop while it scrolls | states: data-axis=block|inline|both (always); data-overscroll=allow|contain (always); data-sticky-containment=when-scrollable|always (always); data-full-bleed (set when full_bleed: is given); data-fits (written by the controller while nothing overflows a requested axis and sticky_containment: is when_scrollable: the viewport clips); data-scrolls-inline (written by the controller while the inline axis is requested and overflows); data-scrolls-block (written by the controller while the block axis is requested and overflows); data-astryx-component-scrollable-area-size (set when a size is given: the name its <style> block is scoped to)
- PART `astryx-component-scrollable-area-content` - The real content box inside the viewport, observed with it | states: data-astryx-component-scrollable-area-inset (set when padding is given: the name its <style> block is scoped to) | vars: --astryx-container-padding-inline-start (The content's inline start padding, published for what bleeds inside); --astryx-container-padding-inline-end (The content's inline end padding); --astryx-container-padding-block-start (The content's block start padding); --astryx-container-padding-block-end (The content's block end padding)
- WIRING root: `community--astryx-component-scrollable-area` registers; values axis, sticky; actions morphed on turbo:morph-element
- RULE: label: is required: name what a keyboard user will scroll ("Activity history"). role: stays :group unless the area belongs in landmark navigation.
- RULE: Give the area a height (height: 300) or put it in a box that has one: without one it grows with its content and never scrolls.
- RULE: Pick axis: from intent: :block (default) for a list, :inline for a rail, :both for a board. Never put another overflow wrapper round it.
- RULE: Pad with padding:, padding_inline: and the other steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8, 10), never on the children, so what bleeds inside reaches the edges. full_bleed: is for a viewport that reaches the container's edge.
- RULE: While it overflows the area is a tab stop even when it holds focusable controls, so the keyboard can scroll it before reaching them.
