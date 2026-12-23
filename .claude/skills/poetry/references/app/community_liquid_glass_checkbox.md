# community_liquid_glass_checkbox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_checkbox (`liquid_glass_checkbox`)

Class: Community::LiquidGlassCheckbox::Component - BEM block `community-liquid_glass_checkbox`.
- `checked:` (boolean) - default true - Checked when rendered (the original's default is true).
- `color:` (string) - The fill while checked: any CSS colour or var() (the theme's primary when unset).
- `description:` (string) - A second, quieter line under the label, which describes the checkbox.
- `disabled:` (boolean) - default false - Dims it to 40% and stops it toggling; it submits nothing.
- `id:` (string) - The control's DOM id, which the label points at.
- `label:` (string) - The text beside the box, which names it; blank renders the box alone.
- `name:` (string) - The form name: present renders the hidden inputs that submit it.
- `shape:` (symbol) - one of rounded|circle, default "rounded" - :rounded (corners at 30% of the box) or :circle.
- `size:` (symbol) - one of sm|md|lg, default "md" - :sm, :md or :lg: a box of 18, 22 or 28 px.
- `swell:` (float) - default 1.18 - How much the glass cap grows while pressed.
- `value:` (string) - default "1" - What the checkbox submits when checked.
- PART `liquid-glass-checkbox` - The row: the box and its label | states: data-shape=rounded|circle (always - shape:); data-size=sm|md|lg (always - size:); data-disabled=true (set when disabled: is); data-color (set when color: is: the check turns white); data-liquid-glass-checkbox-ready (once the glass has drawn: Poetry's box gives way to the canvas) | vars: --liquid-glass-checkbox-fill (The fill while checked: color:, else the theme's primary); --liquid-glass-checkbox-mark (The check: the theme's primary-foreground, white with color:)
- PART `liquid-glass-checkbox-box` - Holds Poetry's checkbox, its hidden inputs and the canvas; the glass's host
- PART `liquid-glass-checkbox-canvas` - The canvas the well, the fill, the check and the glass cap are drawn in
- PART `liquid-glass-checkbox-label` - The label pointing at the checkbox
- PART `liquid-glass-checkbox-text` - The label's text, which names the checkbox
- PART `liquid-glass-checkbox-description` - The description under the label, which describes the checkbox
- WIRING root: `community--liquid-glass-checkbox` registers; values box, shape, swell, color (if color?)
- WIRING canvas: `community--liquid-glass-checkbox` targets canvas
- RULE: checked: defaults to true, as the original's does: a form passes checked: from its record.
- RULE: Give it name: to submit it with a form ("1" when checked, "0" when not); a disabled checkbox submits nothing.
- RULE: label: names it and sits beside it; with label: blank, pass aria: { label: } (or "aria-label":), which goes to the control.
- RULE: color: is any CSS colour or var() and takes a white check; unset, the fill is the theme's primary and the check primary-foreground.
