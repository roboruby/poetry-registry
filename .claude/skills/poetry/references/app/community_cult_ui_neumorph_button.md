# community_cult_ui_neumorph_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_neumorph_button (`cult_ui_neumorph_button`)

Class: Community::CultUiNeumorphButton::Component - BEM block `community-cult_ui_neumorph_button`.
- `intent:` (symbol) - one of default|primary|secondary|danger, default "default", required - The colour: :default (dark brown), :primary (blue), :secondary (white) or :danger (red).
- `size:` (symbol) - one of small|medium|large, default "medium", required - :small (36px), :medium (44px, upper case) or :large (56px).
- `disabled:` (boolean) - default false - Disables the button: paler, flat and half opaque.
- `full_width:` (boolean) - default false - Spans the width of its container.
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `loading:` (boolean) - default false - Pending: disabled and aria-busy, a spinner before the label, the label dimmed.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `cult-ui-neumorph-button` - The button (or link): Poetry's, wearing the face, the edge, the glow and the motion | states: data-intent=default|primary|secondary|danger (always - intent:); data-full-width (full_width: is set); data-loading (loading: is set (aria-busy rides along))
- PART `cult-ui-neumorph-button-label` - The label: the content block, dimmed while loading
- RULE: The visible text is the content block: cult_ui_neumorph_button(intent: :primary) { "Save" }.
- RULE: Show a pending action with loading: true, set by the server; never a disabled button with a hand-made spinner.
- RULE: Navigation passes href: (a real link); a form's submit passes type: :submit. Never inline JavaScript.
