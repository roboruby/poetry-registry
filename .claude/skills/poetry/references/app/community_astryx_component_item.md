# community_astryx_component_item - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_item (`astryx_component_item`)

Class: Community::AstryxComponentItem::Component - BEM block `community-astryx_component_item`.
REQUIRED - one of a content block / label: (the row's label); a call satisfying none raises.
- `align:` (symbol) - one of center|start|first_line, default "center" - Where start and end content sit: center on the text, start at its top, first_line centred on the label's first line.
- `as:` (symbol) - one of div|li|span, default "div" - The root element: div, li or span.
- `button:` (any) - true, or a Hash of attributes for the row's button (data: { action: ... }, commandfor:, command:): the whole row clicks it.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - Block padding: compact 4px, balanced 8px, spacious 12px (and 12px inline).
- `description:` (string) - Supporting text under the label (beside it with layout: :inline), one line with an ellipsis.
- `description_lines:` (integer) - Clamps the description to 1 to 10 lines with an ellipsis.
- `disabled:` (boolean) - default false - Half strength and no action; a link or button row keeps its tab stop with aria-disabled.
- `highlighted:` (boolean) - default false - The hover look, for a parent that moves focus with the keyboard.
- `href:` (string) - Makes the label a link over the label and description.
- `label:` (string) - The row's text, on one line with an ellipsis unless label_lines: says more.
- `label_lines:` (integer) - Clamps the label to 1 to 10 lines with an ellipsis.
- `layout:` (symbol) - one of stacked|inline, default "stacked" - stacked puts the description under the label; inline keeps both on one line.
- `rel:` (string) - The link's rel tokens.
- `selected:` (boolean) - default false - The selected fill, with aria-current="true" (aria-selected under a selectable role).
- `target:` (string) - The link's target; _blank adds noopener and noreferrer to rel.
Slots: start_content (Before the label: an icon, an avatar, a checkbox (Poetry's item media part).), end_content (After the label: a badge, a timestamp, a button (Poetry's item actions part).), marker (A list bullet or counter before the start content.).
- PART `astryx-component-item` - The row: Poetry's item root (div, li or span) with the item's states. Poetry's item-header (holding the marker), item-media (start content), item-content, item-title, item-description and item-actions (end content) are its parts | states: data-density=compact|balanced|spacious (always); data-align=center|start|first-line (always); data-layout=stacked|inline (always); data-action=link|button (set when the row is a link or a button); data-highlighted (set when highlighted: is true); data-selected (set when selected: is true); data-disabled (set when disabled: is true, beside aria-disabled="true")
- PART `astryx-component-item-action` - The row's own <a> or <button> inside the title, holding the label
- PART `astryx-component-item-label` - The label's text | states: data-lines (the clamp, 1 to 10; absent on a rich label that wraps)
- PART `astryx-component-item-description` - The description's text inside Poetry's item-description | states: data-lines (the clamp, 1 to 10)
- PART `astryx-component-item-marker` - The marker inside Poetry's item-header
- RULE: label: names the row; a block's own output, when there is any, is a rich label in its place.
- RULE: href: makes the label a link and button: a button (button: { data: { action: "click->files#open" } }); never wrap the row in an <a> or a <button>.
- RULE: Controls in with_start_content and with_end_content stay their own; keep the row's own action in href: or button:.
- RULE: selected: true sets aria-current="true" (aria-selected under a selectable role:); highlighted: is the hover look a parent sets for keyboard focus.
