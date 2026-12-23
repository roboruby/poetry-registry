# community_astryx_component_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_list (`astryx_component_list`)

Class: Community::AstryxComponentList::Component - BEM block `community-astryx_component_list`.
Content block REQUIRED (the rows: list.item(label: ...) for each) - a blockless call raises.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The rows' block padding: compact 4px, balanced 8px, spacious 12px (and 12px inline).
- `dividers:` (boolean) - default false - Rules a 1px border-colour line under every row but the last, with square rows.
- `edge:` (symbol) - one of padded|flush|outset|bleed, default "padded" - padded, flush, outset or bleed: where the rows' text and backgrounds sit against the container.
- `header:` (string) - Body text above the rows, which names the list.
- `list_style:` (symbol) - one of none|disc|circle|square|decimal|lower_alpha|lower_roman, default "none" - none, disc, circle, square, decimal, lower_alpha or lower_roman; the last three render an <ol>.
- `start:` (integer) - The first counter's number (1 by default).
Slots: heading (Rich content above the rows in place of header: (a heading, a label with an icon); it names the list.).
- PART `astryx-component-list` - The <ul> (or <ol> for a counted style) with role=list, its rows the item's <li> rows | states: data-density=compact|balanced|spacious (always); data-edge=padded|flush|outset|bleed (always); data-list-style=none|disc|circle|square|decimal|lower-alpha|lower-roman (always); data-dividers (set when dividers: is true); data-astryx-component-list-start (set with start:, the name its <style> block is scoped to)
- PART `astryx-component-list-wrapper` - With a header, the column holding the header above the list
- PART `astryx-component-list-header` - The header, which the list's aria-labelledby names
- PART `astryx-component-list-marker` - A row's bullet or counter inside the item's marker part | states: data-marker=disc|circle|square|decimal|lower-alpha|lower-roman (always)
- RULE: Render the rows in the block with list.item(label:, ...); never put another element straight inside the list.
- RULE: A row's action is list.item's href: or button:; controls in its start and end content stay their own.
- RULE: header: names the list for assistive technology; give a list without one an aria-label.
- RULE: edge: :outset or :bleed reaches into an Astryx card's or section's padding; elsewhere it looks padded.
