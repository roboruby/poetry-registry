# community_magicui_rainbow_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_rainbow_button (`magicui_rainbow_button`)

Class: Community::MagicuiRainbowButton::Component - BEM block `community-magicui_rainbow_button`.
- `size:` (symbol) - one of default|sm|lg|icon, default "default", required - default, sm, lg, or icon (a square for one icon; pass label:).
- `variant:` (symbol) - one of default|outline, default "default", required - default: a primary face; outline: the page's background with a border.
- `disabled:` (boolean) - default false - Dims the button and ignores the pointer (aria-disabled, and no href, on a link).
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `label:` (string) - The accessible name, for an icon-only button.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `magicui-rainbow-button` - The button (or link): its face, its rainbow edge and, in ::before, the glow beneath it
- RULE: The visible text is the content block; size: :icon needs label: as the accessible name.
- RULE: Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript.
- RULE: The rainbow is fixed; recolour it with the --color-1 to --color-5 custom properties.
