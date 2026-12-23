# community_manifest_amount_input - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_amount_input (`manifest_amount_input`)

Class: Community::ManifestAmountInput::Component - BEM block `community-manifest_amount_input`.
- `confirmable:` (boolean) - default false - Shows a Confirm button that dispatches community--manifest-amount-input:confirm.
- `currency:` (string) - default "EUR" - The ISO currency code whose symbol prefixes the amounts.
- `label:` (string) - default "Amount" - The text beside the amount.
- `max:` (integer) - default 10000 - The largest amount.
- `min:` (integer) - default 0 - The smallest amount.
- `presets:` (any) - default [] - Quick-pick amounts shown as buttons.
- `step:` (integer) - default 10 - How far the minus and plus buttons move the amount.
- `value:` (integer) - default 0 - The amount shown first, clamped to min..max.
- PART `manifest-amount-input` - The card holding the amount row and the presets row
- PART `manifest-amount-input-stepper` - The minus button, the amount and the plus button
- PART `manifest-amount-input-amount` - The amount, a button that turns into a text field when pressed
- PART `manifest-amount-input-preset` - One preset amount | states: aria-pressed=true when it is the amount
- WIRING root: `community--manifest-amount-input` registers; values amount, min, max, step, symbol
- WIRING decrement: `community--manifest-amount-input` actions decrement on click; targets decrement
- WIRING increment: `community--manifest-amount-input` actions increment on click; targets increment
- WIRING display: `community--manifest-amount-input` actions edit on click; targets display
- WIRING editor: `community--manifest-amount-input` targets editor
- WIRING input: `community--manifest-amount-input` actions type on input, commit on blur, commitOnEnter on keydown; targets input
- WIRING preset: `community--manifest-amount-input` actions pick on click; targets preset
- WIRING confirm: `community--manifest-amount-input` actions confirm on click
- RULE: presets: is a list of whole amounts shown as quick-pick buttons, in the currency's symbol.
- RULE: value: is clamped to min..max; the minus and plus buttons step by step:.
- RULE: Confirm only dispatches community--manifest-amount-input:confirm with { value }; the host page acts on it.
