# community_liquid_glass_switch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_switch (`liquid_glass_switch`)

Class: Community::LiquidGlassSwitch::Component - BEM block `community-liquid_glass_switch`.
- `checked:` (boolean) - default false - On when rendered.
- `color:` (string) - The track while on: any CSS colour or var() (the theme's primary when unset).
- `description:` (string) - A second, quieter line under the label, which describes the switch.
- `disabled:` (boolean) - default false - Dims it to 40% and stops it toggling; it submits nothing.
- `id:` (string) - The control's DOM id, which the label points at.
- `knob_bounce:` (float) - default 0.3 - How much the knob overshoots as it settles.
- `label:` (string) - The text beside the switch, which names it; blank renders the switch alone.
- `label_side:` (symbol) - one of left|right, default "right" - :right or :left: which side of the switch the label sits on.
- `lens_scale:` (float) - default 1.55 - Size of the travelling lens relative to the resting knob.
- `name:` (string) - The form name: present renders the hidden inputs that submit it.
- `refraction:` (float) - default 26 - How far the lens bends the track.
- `size:` (symbol) - one of sm|md|lg, default "md" - :sm, :md or :lg: a track 22, 28 or 36 px tall.
- `value:` (string) - default "1" - What the switch submits when on.
- PART `liquid-glass-switch` - The row: the switch and its label | states: data-size=sm|md|lg (always - size:); data-label-side=left|right (always - label_side:); data-disabled=true (set when disabled: is); data-default-fill (set when color: is not: the dark scheme's on knob takes primary-foreground); data-liquid-glass-switch-ready (once the glass has drawn: Poetry's track and thumb give way to the canvas) | vars: --liquid-glass-switch-fill (The track while on: color:, else the theme's primary); --liquid-glass-switch-knob (The knob's centre: white, or primary-foreground on a default-filled switch that is on in the dark scheme); --liquid-glass-switch-knob-edge (The knob's edge: a step towards the foreground from the centre when the centre is not white)
- PART `liquid-glass-switch-box` - Holds Poetry's switch, its hidden inputs and the canvas; the glass's host
- PART `liquid-glass-switch-canvas` - The canvas the track and the glass knob are drawn in
- PART `liquid-glass-switch-label` - The label pointing at the switch
- PART `liquid-glass-switch-text` - The label's text, which names the switch
- PART `liquid-glass-switch-description` - The description under the label, which describes the switch
- WIRING root: `community--liquid-glass-switch` registers; values height, color (if color?), lens_scale, refraction, knob_bounce
- WIRING canvas: `community--liquid-glass-switch` targets canvas
- RULE: checked: defaults to false, as the original's does: a form passes checked: from its record.
- RULE: Give it name: to submit it with a form ("1" when on, "0" when off); a disabled switch submits nothing.
- RULE: label: names it and sits beside it; with label: blank, pass aria: { label: } (or "aria-label":), which goes to the control.
- RULE: color: is the track while on, any CSS colour or var(); unset, it is the theme's primary.
