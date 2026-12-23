# community_cult_ui_bg_animate_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_bg_animate_button (`cult_ui_bg_animate_button`)

Class: Community::CultUiBgAnimateButton::Component - BEM block `community-cult_ui_bg_animate_button`.
- `animation:` (symbol) - one of spin|pulse|spin-slow|spin-fast - How the gradient moves: spin (4s a turn), spin-slow (8s), spin-fast (2s) or pulse; none holds it still.
- `gradient:` (symbol) - one of sunrise|ocean|candy|forest|sunset|nebula|default - The background gradient; none leaves the button transparent. sunrise has no gradient of its own.
- `rounded:` (symbol) - one of full|xl|2xl|3xl|sm|xs|base, default "full", required - The corners: full, xl, 2xl, 3xl, sm, xs or base.
- `shadow:` (symbol) - one of flat|soft|base|deep|deeper, default "soft", required - The bevel: flat, soft, base, deep or deeper.
- `size:` (symbol) - one of sm|default|lg, default "default", required - The padding and text size: sm, default or lg.
- `disabled:` (boolean) - default false - Ignores the pointer, drawn at full strength as the original's is (aria-disabled, and no href, on a link).
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `cult-ui-bg-animate-button` - The button (or link) that clips the gradient to its corners; disabled natively, or aria-disabled on a link
- PART `cult-ui-bg-animate-button-gradient` - The decorative gradient layer behind the face, rendered when gradient: paints one
- PART `cult-ui-bg-animate-button-face` - The face over the gradient: the label, the padding and the bevel
- RULE: The visible text is the content block; with none the button reads "Button".
- RULE: gradient: paints the background and animation: moves it; an animation without a gradient does nothing.
- RULE: Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript.
