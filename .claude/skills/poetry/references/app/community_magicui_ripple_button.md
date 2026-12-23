# community_magicui_ripple_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_ripple_button (`magicui_ripple_button`)

Class: Community::MagicuiRippleButton::Component - BEM block `community-magicui_ripple_button`.
- `disabled:` (boolean) - default false - Disables the button.
- `duration:` (integer) - default 600 - How long a ripple lasts, in milliseconds.
- `ripple_color:` (string) - default "currentColor" - The ripple's colour, any CSS colour.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type.
- PART `magicui-ripple-button` - The button
- PART `magicui-ripple-button-label` - The label, above the ripples
- PART `magicui-ripple-button-layer` - The layer the ripples are drawn in
- WIRING root: `community--magicui-ripple-button` registers; values duration, color; actions ripple on click
- WIRING layer: `community--magicui-ripple-button` targets layer
- RULE: The visible text is the content block; with none the button reads "Button".
- RULE: ripple_color: is any CSS colour, default currentColor; duration: is milliseconds.
- RULE: In a form pass type: :submit. Never inline JavaScript.
