# community_react_aria_tailwind_combobox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_combobox (`react_aria_tailwind_combobox`)

Class: Community::ReactAriaTailwindCombobox::Component - BEM block `community-react_aria_tailwind_combobox`.
- `allows_custom_value:` (boolean) - default false - Single only: typed text that matches no option is kept as the value (selected: may hold it).
- `description:` (string) - Help text under the field.
- `disabled:` (boolean) - default false - Disables the input and the button.
- `error_message:` (string) - An error under the field; marks the field invalid.
- `items:` (any) - default [] - The options: { value:, label:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The visible field label, the input's accessible name.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `open:` (boolean) - default false - Server-renders the list open.
- `placeholder:` (string) - The input's placeholder.
- `query_param:` (string) - default "q" - The parameter src: receives the typed text in.
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - one of single|multiple, default "single" - single or multiple.
- `src:` (string) - A URL answering JSON options for the typed text; the list then comes from the host, not items:.
- `value_placeholder:` (string) - default "No items selected" - Multiple only: what the selection line says while nothing is selected.
- PART `react-aria-tailwind-combobox` - The scope wrapper: carries the Tailwind look over the composed css combo box | states: data-disabled (the field is disabled)
- RULE: Takes react_aria_css_combobox's options: items: ({ value:, label:, disabled: }, or { section:, items: [...] } for a group under a header), selection_mode: (:single, :multiple), selected:, label:, placeholder:, description:, error_message:, name:, open:, disabled:, value_placeholder:, allows_custom_value:, src:, query_param:.
- RULE: Always pass label: (the visible field label) so the input has an accessible name.
- RULE: Listen for community--react-aria-css-combobox:change (detail.values) or pass name: to submit the selection in a form.
