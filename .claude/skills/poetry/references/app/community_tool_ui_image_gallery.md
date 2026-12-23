# community_tool_ui_image_gallery - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_image_gallery (`tool_ui_image_gallery`)

Class: Community::ToolUiImageGallery::Component - BEM block `community-tool_ui_image_gallery`.
- `description:` (string) - A line below the heading.
- `id:` (string) - The tool call's id, written to data-tool-ui-id.
- `images:` (any) - required - The images: hashes with id, src, alt, width, height, and optional title, caption and source { label, url }.
- `title:` (string) - The heading above the grid.
- PART `tool-ui-image-gallery` - The article root
- PART `tool-ui-image-gallery-header` - The title and description
- PART `tool-ui-image-gallery-grid` - The grid of thumbnails
- PART `tool-ui-image-gallery-item` - One thumbnail
- PART `tool-ui-image-gallery-lightbox` - The full-screen dialog
- PART `tool-ui-image-gallery-slide` - One image with its title, caption and source in the lightbox
- PART `tool-ui-image-gallery-caption` - A slide's title, caption and source; a click on it keeps the lightbox open
- WIRING root: `community--tool-ui-image-gallery` registers
- WIRING thumb: `community--tool-ui-image-gallery` actions open on click; targets thumb
- WIRING image: `community--tool-ui-image-gallery` actions failed on error; targets image
- WIRING fallback: `community--tool-ui-image-gallery` targets fallback
- WIRING dialog: `community--tool-ui-image-gallery` actions dismiss on click, cancel on cancel, closed on close; targets dialog
- WIRING close: `community--tool-ui-image-gallery` actions close on click
- WIRING slide: `community--tool-ui-image-gallery` targets slide
- WIRING slide_image: `community--tool-ui-image-gallery` targets slideImage
- RULE: images: is a list of hashes with id, src, alt, width and height (required), and title, caption and source { label, url } (optional).
- RULE: width and height decide the layout: a portrait image (narrower than 0.9 of its height) spans two rows.
- RULE: A source url must be http or https, or relative; anything else shows the label without a link.
