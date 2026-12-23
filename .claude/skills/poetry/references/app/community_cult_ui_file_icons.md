# community_cult_ui_file_icons - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_file_icons (`cult_ui_file_icons`)

Class: Community::CultUiFileIcons::Component - BEM block `community-cult_ui_file_icons`.
- `label:` (string) - A name for the icon. Without it the icon is decorative and hidden from assistive technology.
- `language:` (string) - A file language (json, css, js, jsx, ts, tsx, typescript) in place of name:; any other language draws the file icon. Sized size-4 unless class: sets a size.
- `name:` (string) - The glyph's key: logo, twitter, github, radix, aria, npm, yarn, pnpm, react, tailwind, google, apple, paypal, spinner, json, ts, css, bash or v0.
- PART `cult-ui-file-icons` - The icon's svg
- RULE: name: takes one of the glyph keys (logo, twitter, github, radix, aria, npm, yarn, pnpm, react, tailwind, google, apple, paypal, spinner, json, ts, css, bash, v0); language: maps a file language to a glyph. Give one of them.
- RULE: An icon is decorative (aria-hidden) unless label: names it.
