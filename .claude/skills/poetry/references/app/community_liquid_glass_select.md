# community_liquid_glass_select - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_select (`liquid_glass_select`)

Class: Community::LiquidGlassSelect::Component - BEM block `community-liquid_glass_select`.
- `default_value:` (string) - The option chosen at first when value: is left out.
- `disabled:` (boolean) - default false - Dims the button to 40% and stops it opening.
- `id:` (string) - The button's DOM id, which the label points at.
- `label:` (string) - The field's label, above the button, which names it.
- `name:` (string) - The form field the value is submitted under (Poetry's hidden native select).
- `options:` (any) - default [] - The choices, in order: { value:, label:, disabled: } hashes.
- `placeholder:` (string) - Shown on the button while nothing is chosen.
- `tempo:` (symbol) - one of default|quick - :quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset.
- `value:` (string) - The chosen option's value; left out, default_value:, else nothing is chosen.
- PART `liquid-glass-select` - The field: the label above Poetry's select (16rem wide unless class: says otherwise)
- WIRING root: `community--liquid-glass-select` registers; values tempo (if tempo)
- RULE: Give it label: and options: [{ value:, label:, disabled: }]; name: submits the value with a form.
- RULE: Options are values. A list of actions is liquid_glass_dropdown_menu, not this.
- RULE: The button is clear glass: put something behind it to bend (a pattern, an image), as the demo does.
- RULE: Listen for poetry:select:change (detail: value, label, previous), which bubbles from it.
