# community_liquid_glass_tabs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_tabs (`liquid_glass_tabs`)

Class: Community::LiquidGlassTabs::Component - BEM block `community-liquid_glass_tabs`.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal", required - :horizontal (side by side) or :vertical (stacked, the lens dragged up and down).
- `size:` (symbol) - one of sm|md|lg, default "md", required - :sm, :md or :lg: segments 28, 32 or 40 px tall.
- `highlight_class:` (string) - Classes of the resting pill, replacing its colour; its background is the lens's colour.
- `label:` (string) - The group's accessible name (aria-label); required unless aria-labelledby is given.
- `name:` (string) - Submits the selected value under this name with the form around it.
- `options:` (any) - default "dynamic" - The segments: { value:, label:, icon:, aria_label:, html: } hashes. icon: is a Lucide name; aria_label: names an icon alone; html: are the option's button attributes (command:, commandfor: and value: point it at another element).
- `value:` (string) - The selected option's value; none selected when blank.
- PART `liquid-glass-tabs` - The radiogroup: the track, one tab stop, the glass's host | states: data-liquid-glass-host (always - marks the glass's host); data-liquid-glass-moving (while the lens shows: the flat pill hides); data-liquid-glass-traveling (while the lens is clear glass: the selected label reads as unselected) | vars: --liquid-glass-tabs-raised (The resting pill in the dark scheme)
- PART `liquid-glass-tabs-lens` - The canvas the lens is drawn in, placed and sized by the controller
- PART `liquid-glass-tabs-highlight` - The resting pill, inside the selected option; its colour is the lens's
- PART `liquid-glass-tabs-icon` - An option's icon
- PART `liquid-glass-tabs-label` - An option's label
- PART `liquid-glass-tabs-input` - The hidden radio beside each option, which a form submits
- WIRING root: `poetry--core--radio-group` registers; values value (if value?); actions entryCheck on poetry--core--roving-focus:entry | `poetry--core--roving-focus` registers; values orientation, loop; actions keydown on keydown | `community--liquid-glass-tabs` registers; values orientation; actions entered on poetry--core--roving-focus:entry, morphed on turbo:morph-element
- WIRING lens: `community--liquid-glass-tabs` targets lens
- WIRING spare: `community--liquid-glass-tabs` targets spare
- WIRING option: `poetry--core--radio-group` actions check on click
- WIRING input: `poetry--core--radio-group` targets input
- BEHAVIOR roving_focus (on root) - Arrow, Home and End keys move focus across the group's items.
- RULE: options: is an array of { value:, label: } hashes (icon: a Lucide name, aria_label: for an icon alone); two to five short options.
- RULE: Name the group with label: (or aria: { labelledby: }): an unnamed radiogroup fails the audit.
- RULE: It switches a view or a range in place; to move between pages use links, for a long list use a select.
- RULE: name: submits the selected value with the form around it; selecting dispatches poetry:radio-group:change (detail: value, previous) on the root.
- RULE: highlight_class: replaces the resting pill's colour classes; its background is the lens's colour.
