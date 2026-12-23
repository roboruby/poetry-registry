# community_magicui_scroll_progress - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_scroll_progress (`magicui_scroll_progress`)

Class: Community::MagicuiScrollProgress::Component - BEM block `community-magicui_scroll_progress`.
- `from:` (string) - default "var(--chart-1)" - The gradient's first colour.
- `position:` (symbol) - one of top|bottom|inline, default "top" - top or bottom pins the bar to the viewport edge; inline leaves it in place.
- `target:` (string) - The id of the element whose scroll the bar follows; the page when blank.
- `to:` (string) - default "var(--chart-5)" - The gradient's last colour.
- `via:` (string) - default "var(--chart-3)" - The gradient's middle colour.
- PART `magicui-scroll-progress` - The gradient bar
- RULE: Use one per page, for long reading; it is decorative. from:, via: and to: take any CSS colour.
