# community_cult_ui_halo_switch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_switch (`cult_ui_halo_switch`)

Class: Community::CultUiHaloSwitch::Component - BEM block `community-cult_ui_halo_switch`.
- `checked:` (boolean) - default false - The server-rendered on state.
- `disabled:` (boolean) - default false - Disables the switch.
- `label:` (string) - The switch's accessible name, for one with no visible label.
- `name:` (string) - Names the hidden input, making the switch a form participant.
- `required:` (boolean) - default false - Marks the switch required via aria-required.
- `size:` (symbol) - default "default" - default is 40 by 22; sm is 34 by 18.
- `translucent:` (boolean) - default true - A frosted shell with an underglow behind it; false paints the shell solid.
- `unchecked_value:` (string) - default "0" - Submitted when the switch is off. Ignored without name:.
- `value:` (string) - default "1" - Submitted when the switch is on. Ignored without name:.
- PART `cult-ui-halo-switch` - The root: the pill holding the underglow and the shell | states: data-translucent=true|false (always - translucent:); data-size=default|sm (always - size:)
- PART `cult-ui-halo-switch-underglow` - The layer behind the shell, clipped to the pill, holding the glows
- PART `cult-ui-halo-switch-glow-warm` - The pink and violet glow rising from the bottom
- PART `cult-ui-halo-switch-glow-cool` - The blue glow falling from the top left
- PART `cult-ui-halo-switch-shell` - The bordered, shadowed pill the track sits in
- PART `switch` - Poetry's switch, its track and thumb restyled by this item
- PART `switch-thumb` - Poetry's thumb, gliding on a spring
- RULE: checked:, name:, value:, unchecked_value:, disabled:, required:, label: and every other keyword (id:, aria:, data:) go to Poetry's switch; class: goes to the root. Give each switch an accessible name: label: or a visible label whose for= is the switch's id:.
- RULE: The switch is Poetry's: a click or Space flips it and the thumb glides on a spring; nothing else is needed.
