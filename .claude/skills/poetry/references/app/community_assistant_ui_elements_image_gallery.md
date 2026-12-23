# community_assistant_ui_elements_image_gallery - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_image_gallery (`assistant_ui_elements_image_gallery`)

Class: Community::AssistantUiElementsImageGallery::Component - BEM block `community-assistant_ui_elements_image_gallery`.
- `images:` (any) - default [] - The images: {id:, src:, alt:, caption:, source: {label:, url:}} hashes.
- `max_visible:` (any) - default 6 - How many thumbnails the grid shows (at least 1).
- PART `assistant-ui-elements-image-gallery` - The gallery
- PART `assistant-ui-elements-image-gallery-grid` - The thumbnail grid (the dialog's composed trigger)
- PART `assistant-ui-elements-image-gallery-thumb` - One thumbnail button | states: data-index (its image's index); data-failed (set when the image failed to load)
- PART `assistant-ui-elements-image-gallery-overflow` - The +n veil on the last thumbnail
- PART `assistant-ui-elements-image-gallery-stage` - The lightbox's image area
- PART `assistant-ui-elements-image-gallery-slide` - One image in the lightbox (only the current one is shown)
- PART `assistant-ui-elements-image-gallery-caption` - The current image's caption
- PART `assistant-ui-elements-image-gallery-source` - The current image's source, a link or plain text
- PART `assistant-ui-elements-image-gallery-counter` - The n / total counter
- PART `assistant-ui-elements-image-gallery-previous` - The previous image button
- PART `assistant-ui-elements-image-gallery-next` - The next image button
- WIRING root: `community--assistant-ui-elements-image-gallery` registers; actions morphed on turbo:morph-element
- RULE: images: is a list of {id:, src:, alt:, caption:, source: {label:, url:}} hashes; caption and source are optional.
- RULE: max_visible: (default 6) caps the thumbnails; the last one shows +n and the lightbox reaches every image.
- RULE: Opening an image dispatches community--assistant-ui-elements-image-gallery:open with detail { id }.
