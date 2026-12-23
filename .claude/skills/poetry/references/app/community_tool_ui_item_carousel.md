# community_tool_ui_item_carousel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_item_carousel (`tool_ui_item_carousel`)

Class: Community::ToolUiItemCarousel::Component - BEM block `community-tool_ui_item_carousel`.
- `clickable:` (boolean) - default false - Makes each card a button that dispatches community--tool-ui-item-carousel:item with its id.
- `description:` (string) - A line below the heading.
- `id:` (string) - The tool call's id, written to data-tool-ui-id.
- `items:` (any) - default [] - The items: hashes with id and name, and optional subtitle, image, color and actions [{ id:, label:, variant:, icon:, disabled: }].
- `title:` (string) - The heading above the row.
- PART `tool-ui-item-carousel` - The panel root
- PART `tool-ui-item-carousel-header` - The title and description
- PART `tool-ui-item-carousel-viewport` - The scroll-snap row (role=list)
- PART `tool-ui-item-carousel-item` - One list item holding a card
- PART `tool-ui-item-carousel-card` - One item's card
- PART `tool-ui-item-carousel-media` - The square image or colour swatch
- PART `tool-ui-item-carousel-actions` - A card's action buttons
- PART `tool-ui-item-carousel-previous` - The previous button | states: data-visible (there is more to the left)
- PART `tool-ui-item-carousel-next` - The next button | states: data-visible (there is more to the right)
- WIRING root: `community--tool-ui-item-carousel` registers
- WIRING viewport: `community--tool-ui-item-carousel` actions scrolled on scroll; targets viewport
- WIRING item: `community--tool-ui-item-carousel` targets item
- WIRING previous: `community--tool-ui-item-carousel` actions previous on click; targets previous
- WIRING next: `community--tool-ui-item-carousel` actions next on click; targets next
- WIRING open: `community--tool-ui-item-carousel` actions open on click
- WIRING item_action: `community--tool-ui-item-carousel` actions act on click
- RULE: items: is a list of hashes with id and name (required), and subtitle, image (a URL), color (a CSS colour for the swatch when there is no image) and actions (optional).
- RULE: An action is { id:, label: } with optional variant (default, secondary, outline, ghost, destructive), icon (a lucide name) and disabled.
- RULE: Cards and actions only dispatch community--tool-ui-item-carousel:item and :action; the host page does the work.
