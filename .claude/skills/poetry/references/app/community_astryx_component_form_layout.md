# community_astryx_component_form_layout - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_form_layout (`astryx_component_form_layout`)

Class: Community::AstryxComponentFormLayout::Component - BEM block `community-astryx_component_form_layout`.
- `direction:` (symbol) - one of vertical|horizontal|horizontal_labels, default "vertical" - vertical stacks the fields; horizontal sets them side by side in equal columns; horizontal_labels sets labels in a column beside their controls, stacking at 480px and below.
- `default_entry_error_behavior:` (symbol) - one of complete|blur_or_enter - When date, time and number fields show their own entry errors (complete or blur_or_enter), published as data-default-entry-error-behavior for fields that read it.
- `default_optionality:` (symbol) - one of optional|required - The state the form treats as its default (optional or required), published as data-default-optionality for fields that read it. Poetry's fields show no mark for it.
- PART `astryx-component-form-layout` - The container: its children are the fields it lays out | states: data-direction=vertical|horizontal|horizontal-labels (always - the direction); data-default-optionality=optional|required (set when default_optionality: is); data-default-entry-error-behavior=complete|blur-or-enter (set when default_entry_error_behavior: is)
- RULE: Wrap the layout in a form (form_with) for state and submission: the layout only places fields.
- RULE: Pair fields that belong together (first and last name; city, state and ZIP) in a horizontal layout nested in a vertical one.
- RULE: Use horizontal_labels for settings pages, as the outermost layout: its labels share one column only with fields that are its own children.
- RULE: In horizontal_labels, a poetry_field of orientation :vertical takes the label column; pass hint_position: :above for the original's hint above the control.
