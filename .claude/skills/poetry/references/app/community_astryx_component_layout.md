# community_astryx_component_layout - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_layout (`astryx_component_layout`)

Class: Community::AstryxComponentLayout::Component - BEM block `community-astryx_component_layout`.
- `content_width:` (any) - The width the content is held to and centred in: a number of pixels or a CSS length (60ch, 40rem).
- `default_has_dividers:` (any) - one of true|false - Whether the header and footer parts inside draw their rule when they do not say. Unset, they follow a layout around this one.
- `height:` (symbol) - one of fill|auto, default "fill" - fill takes the container's height and gives the content row the rest; auto grows with the content.
- `padding:` (float) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The inset of this layout's own regions at its outer edges, a step of the spacing scale. Unset, its regions take the container's.
Slots: header (The region above the row: a title bar, ruled off with border-b.), start (The panel before the content (left in a left-to-right page), with its own width and shrink-0.), end (The panel after the content (right in a left-to-right page), with its own width and shrink-0.), footer (The region below the row: actions or a status line, ruled off with border-t.).
- PART `astryx-component-layout` - The outer box: the host's classes land here, and it reaches out over its container's padding | states: data-height=fill|auto (always - the height behaviour); data-has-header (set when the header region is filled; data-has-start, data-has-end and data-has-footer likewise); data-default-has-dividers=true|false (default_has_dividers: is given)
- PART `astryx-component-layout-inner` - The column of header, row and footer; it sets the container padding to zero for what it holds and publishes the --astryx-layout-* properties | states: data-astryx-component-layout-width (set with content_width: - the name its <style> block is scoped to)
- PART `astryx-component-layout-middle` - The row of the start panel, the content region and the end panel; it takes the height the header and footer leave | states: data-content-width=constrained|start|end|column (content_width: is given - how the row holds to it)
- PART `astryx-component-layout-area` - A region's wrapper: the content's is a box that fills the row, the others lay out as their content (display: contents) | states: data-area=header|start|content|end|footer (always - the region)
- RULE: Use a layout for a page or a bounded box with named regions (a header, a side panel, scrolling content, a footer); stack plain items with flex instead.
- RULE: The block is the content; with_header, with_start, with_end and with_footer fill the other regions. A region left empty is absent.
- RULE: height: :fill (the default) needs a container with a height (h-*, an Astryx card held to one, a flex item that fills); the content then scrolls in its own region.
- RULE: Inside an Astryx card or section the layout reaches their edges by itself: never cancel their padding with margins.
- RULE: content_width: holds the content to a width (640 for forms, 960 for content pages); the regions' rules stay full width.
