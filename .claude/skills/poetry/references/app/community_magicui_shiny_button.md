# community_magicui_shiny_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_shiny_button (`magicui_shiny_button`)

Class: Community::MagicuiShinyButton::Component - BEM block `community-magicui_shiny_button`.
- `disabled:` (boolean) - default false - Disables the button natively.
- `type:` (symbol) - one of button|submit|reset, default "button" - The native button type.
- PART `magicui-shiny-button` - The button; it runs the sweep and the pop-in
- PART `magicui-shiny-button-label` - The uppercase label, masked by the sweep
- RULE: The visible text is the content block; it renders uppercase.
- RULE: A form submit passes type: :submit. The label takes the theme's foreground token; the border is the theme's.
