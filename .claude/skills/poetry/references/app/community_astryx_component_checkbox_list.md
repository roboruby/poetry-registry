# community_astryx_component_checkbox_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_checkbox_list (`astryx_component_checkbox_list`)

Class: Community::AstryxComponentCheckboxList::Component - BEM block `community-astryx_component_checkbox_list`.
Content block REQUIRED (the rows: list.item(label: ..., value: ...) for each) - a blockless call raises.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The rows' block padding: compact 4px (with 20px boxes), balanced 8px, spacious 12px.
- `description:` (string) - Help text under the label, which also describes the group.
- `description_lines:` (integer) - Every row's description is clamped to 1 to 10 lines with an ellipsis (one line by default); a row's own description_lines: wins.
- `disabled:` (boolean) - default false - Holds and dims every row; the checkboxes stay focusable and post nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the group on hover and on keyboard focus.
- `dividers:` (boolean) - default false - Rules a line between the rows, which are then square.
- `id:` (string) - The group's DOM id; the label's, description's, status's and rows' ids start with it.
- `label:` (string) - required - The group's label, which names it; always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_lines:` (integer) - Every row's label is clamped to 1 to 10 lines with an ellipsis (one line by default); a row's own label_lines: wins.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:).
- `name:` (string) - The form name: each checked row posts its value as name[], after a blank name[].
- `optional:` (boolean) - default false - The "∙ Optional" mark; it wins over required:.
- `read_only:` (boolean) - default false - Shows every row at full strength and refuses every toggle.
- `required:` (boolean) - default false - At least one box must be checked: the "∙ Required" mark, and the browser blocks a submit while none is (with name:).
- `status:` (symbol) - one of error|warning|success - error, warning or success; error sets aria-invalid on every checkbox.
- `status_message:` (string) - The status's message, under the group with its glyph.
- `value:` (any) - The checked values (an array); every row then needs value:. Without it each row takes checked:.
- PART `astryx-component-checkbox-list` - The role=group holding the rows, named by the label and described by the description | states: data-density=compact|balanced|spacious (always); data-disabled=true (set when disabled: is); data-read-only=true (set when read_only: is)
- PART `astryx-component-checkbox-list-trigger` - With a disabled message, the tooltip's trigger round the group (it takes the tooltip's slot, tooltip-trigger)
- PART `astryx-component-checkbox-list-label` - A row's label: a <label> for its checkbox whose hit area covers the row
- PART `astryx-component-checkbox-list-description` - A row description's hidden copy, which describes its checkbox
- PART `astryx-component-checkbox-list-reason` - The disabled message's hidden copy, which describes the group and each checkbox
- PART `astryx-component-checkbox-list-blank` - With name:, the blank name[] posted before the checked values
- WIRING root: `community--astryx-component-checkbox-list` (if controlled?) registers; values required, live
- RULE: Render the rows in the block with list.item(label:, value:, ...); never put another element straight inside the list.
- RULE: value: is the array of checked values and every row then needs value:; without value: each row takes checked:.
- RULE: Give it name: to post the checked values as name[]; required: blocks a submit only with name:.
- RULE: Explain a disabled group with disabled_message:, never by wrapping it in a tooltip.
- RULE: A row's whole surface toggles its checkbox; put a link or a button in with_end_content, never in the label.
