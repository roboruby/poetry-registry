# community_assistant_ui_elements_sources - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_sources (`assistant_ui_elements_sources`)

Class: Community::AssistantUiElementsSources::Component - BEM block `community-assistant_ui_elements_sources`.
- `hide_trigger:` (boolean) - default false - Drop the pill; the cards render only when open.
- `id:` (string) - The root DOM id.
- `layout:` (string) - default "grid" - "grid" (two columns) or "list".
- `locale:` (string) - default "en-US" - The locale of the published month; en-US when the host has no such locale.
- `open:` (boolean) - default false - The starting state of the cards.
- `sources:` (any) - default [] - The sources: hashes {domain:, title:, url:, snippet:, author:, published_at:}.
- PART `assistant-ui-elements-sources` - The root | states: data-layout (grid or list)
- PART `assistant-ui-elements-sources-trigger` - The pill that opens the cards
- PART `assistant-ui-elements-sources-badge` - One round domain initial inside the pill
- PART `assistant-ui-elements-sources-count` - The number of sources
- PART `assistant-ui-elements-sources-chevron` - The pill's chevron
- PART `assistant-ui-elements-sources-panel` - The cards
- PART `assistant-ui-elements-sources-card` - One source | states: data-linked (true when the card is a link)
- PART `assistant-ui-elements-sources-glyph` - A domain's initial
- PART `assistant-ui-elements-sources-title` - The source's title
- PART `assistant-ui-elements-sources-domain` - The source's domain
- PART `assistant-ui-elements-sources-snippet` - The source's snippet
- PART `assistant-ui-elements-sources-meta` - The author and month
- RULE: sources: is a list of {domain:, title:, url:, snippet:, author:, published_at:}; only title is required.
- RULE: open: is the starting state and the pill flips it in the browser; hide_trigger: true renders the cards only when open.
- RULE: Every url passes safe_href; an unsafe or missing url renders the card as a plain div.
