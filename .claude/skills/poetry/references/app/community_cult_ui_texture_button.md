# community_cult_ui_texture_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_texture_button (`cult_ui_texture_button`)

Class: Community::CultUiTextureButton::Component - BEM block `community-cult_ui_texture_button`.
- `size:` (symbol) - one of default|sm|lg|icon, default "default", required - :sm (28px tall), :default (40px), :lg (44px, 16px text) or :icon (a 36px circle).
- `variant:` (symbol) - one of primary|accent|destructive|secondary|minimal|icon, default "primary", required - :primary (black, near-white in dark), :accent (indigo), :destructive (red), :secondary, :minimal or :icon (pale, muted text).
- `disabled:` (boolean) - default false - Disables the button.
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `label:` (string) - The accessible name; required with size: :icon, where the content is a glyph.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `cult-ui-texture-button` - The button (or link): Poetry's, wearing the border and the rim | states: data-variant=primary|accent|destructive|secondary|minimal|icon (always - variant:); data-size=default|sm|lg|icon (always - size:)
- PART `cult-ui-texture-button-face` - The inner face: its gradient, the text and the content block
- RULE: The visible content is the block: text, or a glyph and text, laid out in a centred row on the face.
- RULE: size: :icon is icon-only and needs label: (the accessible name).
- RULE: Navigation passes href: (a real link); a form's submit passes type: :submit. Never inline JavaScript.
