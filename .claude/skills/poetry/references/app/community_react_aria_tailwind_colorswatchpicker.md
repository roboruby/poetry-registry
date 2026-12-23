# community_react_aria_tailwind_colorswatchpicker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorswatchpicker (`react_aria_tailwind_colorswatchpicker`)

Class: Community::ReactAriaTailwindColorswatchpicker::Component - BEM block `community-react_aria_tailwind_colorswatchpicker`.
- `colors:` (any) - default [] - Swatches: CSS colour strings or { color:, label:, disabled: } hashes.
- `label:` (string) - The group's accessible name.
- `layout:` (string) - one of grid|stack, default "grid" - grid wraps in a row; stack is one column.
- `name:` (string) - default "color" - The form field name of the radio group.
- `value:` (string) - The selected colour, as it appears in colors.
- PART `react-aria-tailwind-colorswatchpicker` - The radio group | states: data-layout=grid|stack (always)
- PART `react-aria-tailwind-colorswatchpicker-item` - One swatch: a label around a hidden radio | states: data-disabled=true (when the colour is disabled)
- PART `react-aria-tailwind-colorswatchpicker-ring` - The selected inner ring, shown while the radio is checked
- RULE: colors: is a list of CSS colour strings, or { color:, label:, disabled: } hashes; label: names a swatch for screen readers.
- RULE: name: is the form field; value: is the selected colour, compared as written.
