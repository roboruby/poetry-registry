# community_cult_ui_cosmic_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_cosmic_button (`cult_ui_cosmic_button`)

Class: Community::CultUiCosmicButton::Component - BEM block `community-cult_ui_cosmic_button`.
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `cult-ui-cosmic-button` - The button (or link) that frames the rim and the face
- PART `cult-ui-cosmic-button-rim` - A clipped layer behind the face; it grows on hover
- PART `cult-ui-cosmic-button-spin` - The oversized conic gradient turning inside a rim
- PART `cult-ui-cosmic-button-face` - The face over the rim: the label, the padding and the shadow
- RULE: The visible text is the content block; with none the button reads "Placeholder text".
- RULE: Navigation passes href: (a real link; target: and rel: land on it); a form submit passes type: :submit. Never inline JavaScript.
