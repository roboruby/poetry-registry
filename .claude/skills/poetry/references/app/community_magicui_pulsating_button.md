# community_magicui_pulsating_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_pulsating_button (`magicui_pulsating_button`)

Class: Community::MagicuiPulsatingButton::Component - BEM block `community-magicui_pulsating_button`.
- `variant:` (symbol) - one of pulse|ripple, default "pulse", required - pulse breathes a ring out and back; ripple sends a ring that fades as it spreads.
- `disabled:` (boolean) - default false - Disables the button natively.
- `distance:` (string) - default "8px" - How far the ring spreads, as a CSS length.
- `duration:` (string) - default "1.5s" - One cycle of the ring, as a CSS time.
- `pulse_color:` (string) - Any CSS colour for the ring; defaults to the button's own background.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type.
- PART `magicui-pulsating-button` - The button; --duration, --distance and --pulse-color ride here as inline custom properties | vars: --magicui-pulsating-button-bg (the button's computed background, which the ring takes without pulse_color: (controller-written))
- PART `magicui-pulsating-button-label` - The label above the ring
- PART `magicui-pulsating-button-ring` - The decorative layer the ring animates on
- WIRING root: `community--magicui-pulsating-button` (if follows_background?) registers
- RULE: The visible text is the content block.
- RULE: pulse_color: is any CSS colour; without it the ring follows the button's own background, a class: that changes it (bg-chart-2) included.
- RULE: duration: and distance: take CSS lengths ("1.5s", "8px"). A form submit passes type: :submit.
