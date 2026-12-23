# community_assistant_ui_image - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_image (`assistant_ui_image`)

Class: Community::AssistantUiImage::Component - BEM block `community-assistant_ui_image`.
- `size:` (symbol) - one of sm|default|lg|full, default "default" - The widest it grows: sm 16rem, default 24rem, lg 512px, full the container.
- `variant:` (symbol) - one of outline|ghost|muted, default "outline" - The frame: outline (a border), ghost (none) or muted (a muted fill).
- `actions:` (boolean) - default false - Adds Download, Copy and (with regenerate_url:) Regenerate below the image.
- `fit:` (symbol) - one of cover|contain, default "contain" - How the image fills a fixed ratio: cover or contain.
- `part:` (any) - required - The image part, a hash with symbol or string keys.
- `ratio:` (string) - one of auto|1:1|4:3|16:9|9:16, default "auto" - The preview's proportions: auto, 1:1, 4:3, 16:9 or 9:16.
- `regenerate_url:` (string) - Where Regenerate posts the part's prompt, as the prompt param.
- `source:` (any) - A credit line, {label:, url:, icon_url:}; label falls back on the url's host.
- PART `assistant-ui-image` - The clipped root; "part_<id>" when the part has an id | states: data-status=running|complete|error (the part's status)
- PART `assistant-ui-image-trigger` - The button-like wrapper that opens the zoom
- PART `assistant-ui-image-preview` - The preview frame | states: data-state=loading|loaded|error (the image's load)
- PART `assistant-ui-image-loading` - The pulsing placeholder until the image loads
- PART `assistant-ui-image-image` - The image
- PART `assistant-ui-image-error` - The panel shown when the image fails to load
- PART `assistant-ui-image-zoom` - The full-screen dialog with the image at its largest
- PART `assistant-ui-image-zoom-image` - The zoomed image
- PART `assistant-ui-image-close` - The zoom's close button
- PART `assistant-ui-image-filename` - The filename below the image
- PART `assistant-ui-image-generating` - The spinner while the part is running
- PART `assistant-ui-image-filtered` - The panel shown when a content filter blocked the image
- PART `assistant-ui-image-source` - The credit line | states: data-icon-failed=true (the site icon failed to load)
- PART `assistant-ui-image-actions` - Download, Copy and Regenerate
- PART `assistant-ui-image-download` - The download link
- PART `assistant-ui-image-copy` - The copy button
- PART `assistant-ui-image-regenerate` - The regenerate form's submit button
- WIRING root: `community--assistant-ui-image` registers; values src (unless)
- WIRING trigger: `community--assistant-ui-image` actions open on click, key on keydown, keyUp on keyup; targets trigger
- WIRING preview: `community--assistant-ui-image` targets preview
- WIRING image: `community--assistant-ui-image` actions loaded on load, failed on error; targets image
- WIRING zoom: `community--assistant-ui-image` actions close on click, closed on close; targets zoom
- WIRING close: `community--assistant-ui-image` targets close
- WIRING source: `community--assistant-ui-image` targets source
- WIRING source_icon: `community--assistant-ui-image` actions iconFailed on error; targets icon
- WIRING copy: `community--assistant-ui-image` actions copy on click
- RULE: part: is an image part hash {id:, type: "image", src:, name:, status:, reason:, prompt:}, symbol or string keys; status is "running", "complete" or "error", and reason: "content-filter" with status "error" shows the blocked panel.
- RULE: source: is {label:, url:, icon_url:}; its url passes through safe_href. Regenerate renders only with regenerate_url: and a prompt on the part, and posts the prompt as the prompt param.
