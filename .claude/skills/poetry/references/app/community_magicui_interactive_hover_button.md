# community_magicui_interactive_hover_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_interactive_hover_button (`magicui_interactive_hover_button`)

Class: Community::MagicuiInteractiveHoverButton::Component - BEM block `community-magicui_interactive_hover_button`.
- `href:` (string) - The link target; renders an <a> in place of the <button>.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type; ignored when the button is a link.
- PART `magicui-interactive-hover-button` - The pill button (or link) that clips the effect
- PART `magicui-interactive-hover-button-dot` - The dot that swells to fill the pill on hover
- PART `magicui-interactive-hover-button-label` - The resting label beside the dot
- PART `magicui-interactive-hover-button-reveal` - The overlay label and arrow that slide in on hover
- RULE: The visible text is the content block; with none the button reads "Button".
- RULE: Navigation passes href: (a real link); a form submit passes type: :submit. Never inline JavaScript.
