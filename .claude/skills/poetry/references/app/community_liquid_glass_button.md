# community_liquid_glass_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_button (`liquid_glass_button`)

Class: Community::LiquidGlassButton::Component - BEM block `community-liquid_glass_button`.
- `material:` (symbol) - one of clear|tinted, default "clear", required - :clear bends the page behind it; :tinted is painted in the button's own bg-* class.
- `size:` (symbol) - one of sm|md|lg|xl, default "md", required - :sm (32px), :md (40px), :lg (48px) or :xl (64px) tall, with the type and icons to match.
- `disabled:` (boolean) - default false - Disables the button: faded, and the glass keeps still.
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `icon:` (symbol) - A Lucide icon's name, drawn beside the label (alone, it needs label:).
- `icon_position:` (symbol) - one of start|end, default "end" - :start or :end: which side of the label the icon takes.
- `label:` (string) - The accessible name, for a button whose content is not text.
- `loading:` (boolean) - default false - Pending, set by the server: disabled, busy and a spinner.
- `pull:` (boolean) - default true - Held and dragged, it follows the pointer a little way, stretches and swings back.
- `tempo:` (symbol) - one of default|quick - :quick changes a label or an icon in 250 ms instead of about 400 (:default).
- `tint:` (float) - Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `liquid-glass-button` - The button (or link): Poetry's, as the glass's host | states: data-material=clear|tinted (always - material:); data-liquid-glass-ready (once the glass's first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured: the colour it ends up)
- PART `liquid-glass-button-text` - The label: the content block, which changes letter by letter
- PART `liquid-glass-button-icon` - The icon beside the label, at its start or its end
- WIRING root: `community--liquid-glass-button` registers
- WIRING text: `community--liquid-glass-button` targets swap
- WIRING icon: `community--liquid-glass-button` targets swap
- RULE: The visible text is the content block: liquid_glass_button { "Save" }; an icon alone needs label:.
- RULE: Tinted glass takes its colour from the button's own background: material: :tinted with a bg-* and a text-* class.
- RULE: Navigation passes href: (a real link); a pending action passes loading: true, set by the server.
- RULE: Its corners are a pill unless class: carries a rounded-* class; its focus ring is an outline.
