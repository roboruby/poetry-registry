# community_magicui_comic_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_comic_text (`magicui_comic_text`)

Class: Community::MagicuiComicText::Component - BEM block `community-magicui_comic_text`.
- `dot_color:` (string) - default "var(--destructive)" - Any CSS colour, for the halftone dots and the inner shadow.
- `fill_color:` (string) - default "#facc15" - Any CSS colour, behind the dots; the original's comic yellow by default.
- `font_size:` (float) - default 5 - The type size in rem; the outline scales with it.
- `outline_color:` (string) - default "var(--foreground)" - Any CSS colour, for the outline and the outer shadow.
- PART `magicui-comic-text` - The lettering
- RULE: The text is the block content; keep it to a few words. font_size: is in rem and also scales the outline.
- RULE: Colours take any CSS colour; the fill defaults to the original's yellow, the dots and outline to theme tokens.
