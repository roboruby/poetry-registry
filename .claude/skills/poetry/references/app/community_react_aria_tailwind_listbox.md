# community_react_aria_tailwind_listbox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_listbox (`react_aria_tailwind_listbox`)

Class: Community::ReactAriaTailwindListbox::Component - BEM block `community-react_aria_tailwind_listbox`.
- `variant:` (symbol) - one of default|dropdown, default "default", required - :default is the 200px bordered list; :dropdown the menu-style list with check marks for a popover.
- `empty_text:` (string) - default "No results." - What an empty list says.
- `items:` (any) - default [] - The options: { value:, label:, description:, disabled: } hashes, or { section:, items: [...] } hashes for a group under a header.
- `label:` (string) - The listbox's accessible name.
- `loading:` (boolean) - default false - Shows the load-more spinner after the last item.
- `name:` (string) - A form field name; the selection is submitted as hidden fields (name[] when multiple).
- `selected:` (list) - default "dynamic" - The selected values.
- `selection_mode:` (symbol) - default "none" - none, single or multiple.
- PART `react-aria-tailwind-listbox` - The scope wrapper: carries the look and any height cap (class:) | states: data-variant=default|dropdown (always)
- RULE: Takes react_aria_css_listbox's options: items: ({ value:, label:, description:, disabled: } or { section:, items: [...] }), selection_mode:, selected:, label:, name:, loading:, empty_text:.
- RULE: Always pass label: so the listbox has an accessible name.
- RULE: variant: :dropdown is the menu-style list for a popover; class: (e.g. max-h-64) on the root caps the height and the list scrolls.
- RULE: Listen for community--react-aria-css-listbox:change (detail.values) or pass name: to submit the selection in a form.
