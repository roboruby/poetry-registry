# community_astryx_component_input_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_input_group (`astryx_component_input_group`)

Class: Community::AstryxComponentInputGroup::Component - BEM block `community-astryx_component_input_group`.
Content block REQUIRED (the members: group.text cells, one poetry_input spreading group.input_attributes, buttons) - a blockless call raises.
- `description:` (string) - Help text between the label and the row.
- `disabled:` (boolean) - default false - Dims the row and the label and marks the row aria-disabled; disable each control too.
- `id:` (string) - required - The row's DOM id; the label's, description's, status's and input's ids start with it.
- `input_label:` (string) - The input's own name, read after the group's label ("Price Amount"); never shown.
- `label:` (string) - required - The group's label, the row's accessible name.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `optional:` (boolean) - default false - Shows the Optional mark; it wins over required:.
- `required:` (boolean) - default false - Shows the Required mark and sets aria-required on the input.
- `size:` (symbol) - one of sm|md|lg, default "md" - The row's height: sm 28px, md 32px, lg 36px; every member fills it.
- `status:` (symbol) - one of error|warning|success - error, warning or success: the row's data-status; no member's border changes.
- `status_message:` (string) - The status's message, shown detached under the row.
- PART `astryx-component-input-group` - The role=group row whose direct children are the joined members; aria-disabled="true" when disabled: is | states: data-size=sm|md|lg (always - the row's height); data-status=error|warning|success (set when status: is)
- PART `astryx-component-input-group-text` - A text cell (group.text): bordered, muted, joined like the other members
- PART `astryx-component-input-group-input-label` - The input's own name (input_label:), for assistive technology only
- RULE: Render the members in the block, in order: group.text("$") for a text cell, one poetry_input spreading group.input_attributes, poetry_button for an action. One input per group.
- RULE: Name the input with input_label: (read after the group's label); never hand-write its id or aria attributes.
- RULE: With disabled: true, disable every control in the group too.
