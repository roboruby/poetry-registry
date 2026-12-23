# community_tool_ui_image - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_image (`tool_ui_image`)

Class: Community::ToolUiImage::Component - BEM block `community-tool_ui_image`.
- `alt:` (string) - required - What the image shows, for accessibility.
- `fit:` (symbol) - one of cover|contain, default "cover" - How the image fills the frame: cover or contain.
- `href:` (string) - Where the picture links to.
- `locale:` (string) - default "en-US" - The language of the card's text.
- `ratio:` (string) - one of auto|1:1|4:3|16:9|9:16, default "auto" - The frame's proportions: auto, 1:1, 4:3, 16:9 or 9:16.
- `source:` (string) - Where the image is from, such as a site's name or domain.
- `source_icon:` (string) - A small round icon address for the source.
- `source_url:` (string) - Where the title and source row link to; without it the row is plain text.
- `src:` (string) - required - The image address.
- `title:` (string) - A title below the image.
- PART `tool-ui-image` - The article root
- PART `tool-ui-image-frame` - The frame holding the picture
- PART `tool-ui-image-meta` - The title and source row
- RULE: src: and alt: are required; alt: describes the picture for people who cannot see it.
- RULE: href: and source_url: must be http, https or a relative path; anything else is dropped.
