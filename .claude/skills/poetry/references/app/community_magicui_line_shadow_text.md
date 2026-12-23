# community_magicui_line_shadow_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_line_shadow_text (`magicui_line_shadow_text`)

Class: Community::MagicuiLineShadowText::Component - BEM block `community-magicui_line_shadow_text`.
- `shadow_color:` (string) - default "var(--foreground)" - Any CSS colour for the shadow lines.
- `tag:` (string) - default "span" - The element: span, div, h1 to h6, p, li, article or section.
- `text:` (string) - The text; the block is used when this is absent.
- PART `magicui-line-shadow-text` - The text element carrying the shadow
- RULE: Plain text only: the shadow repeats the text, so markup inside is not supported. Size it with classes.
- RULE: shadow_color: is any CSS colour or var(--token); the default is the theme foreground.
