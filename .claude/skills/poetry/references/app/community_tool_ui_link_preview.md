# community_tool_ui_link_preview - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_link_preview (`tool_ui_link_preview`)

Class: Community::ToolUiLinkPreview::Component - BEM block `community-tool_ui_link_preview`.
- `description:` (string) - A line or two about the page.
- `domain:` (string) - The site, such as its domain.
- `favicon:` (string) - A small round icon address for the site.
- `fit:` (symbol) - one of cover|contain, default "cover" - How the image fills its frame: cover or contain.
- `href:` (string) - required - Where the card links to.
- `image:` (string) - The preview image address.
- `locale:` (string) - default "en-US" - The language of the card's text.
- `ratio:` (string) - one of auto|1:1|4:3|16:9|9:16, default "16:9" - The image's proportions: auto, 1:1, 4:3, 16:9 or 9:16.
- `title:` (string) - The page's title.
- PART `tool-ui-link-preview` - The article root
- PART `tool-ui-link-preview-image` - The frame holding the image
- PART `tool-ui-link-preview-body` - The site, title and description
- RULE: href: is required and must be http, https or a relative path; anything else leaves the card unlinked.
- RULE: image: and favicon: are addresses; the card bundles no pictures.
