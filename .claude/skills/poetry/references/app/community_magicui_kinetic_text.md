# community_magicui_kinetic_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_kinetic_text (`magicui_kinetic_text`)

Class: Community::MagicuiKineticText::Component - BEM block `community-magicui_kinetic_text`.
- `tag:` (symbol) - one of h1|h2|h3|h4|h5|h6|p|span, default "h1" - The element: h1 to h6, p or span.
- `text:` (string) - required - The text to render, one span per character.
- PART `magicui-kinetic-text` - The text element; class: and other attributes land here
- PART `magicui-kinetic-text-letter` - One letter span
- RULE: text: is a plain string; it is split into one span per character, so keep it short (a headline, not a paragraph).
- RULE: Size and colour come from class: on the root (text-6xl, text-foreground); the effect scales with the font size.
