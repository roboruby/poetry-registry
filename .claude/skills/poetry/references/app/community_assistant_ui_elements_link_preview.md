# community_assistant_ui_elements_link_preview - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_link_preview (`assistant_ui_elements_link_preview`)

Class: Community::AssistantUiElementsLinkPreview::Component - BEM block `community-assistant_ui_elements_link_preview`.
- `description:` (string) - A short description, clamped to two lines.
- `favicon:` (string) - A favicon URL; absent, the site's initial shows.
- `href:` (string) - The link the card opens.
- `image:` (string) - An image URL.
- `image_alt:` (string) - The image's alt text.
- `layout:` (string) - default "card" - "card" or "compact".
- `site_name:` (string) - The site's name; falls back to the host.
- `title:` (string) - The title; falls back to the host.
- PART `assistant-ui-elements-link-preview` - The card | states: data-layout (card or compact)
- PART `assistant-ui-elements-link-preview-image` - The image frame
- PART `assistant-ui-elements-link-preview-favicon` - The favicon
- PART `assistant-ui-elements-link-preview-site-initial` - The site's initial
- PART `assistant-ui-elements-link-preview-site` - The site name
- PART `assistant-ui-elements-link-preview-title` - The title or link
- PART `assistant-ui-elements-link-preview-description` - The description
- WIRING root: `community--assistant-ui-elements-link-preview` registers
- RULE: layout: is "card" or "compact", as a string.
- RULE: href passes through safe_href; an unsafe one renders a span, not an anchor.
- RULE: image: and favicon: are URLs the host supplies; a broken one is hidden in the browser.
