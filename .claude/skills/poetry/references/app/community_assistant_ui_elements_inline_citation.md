# community_assistant_ui_elements_inline_citation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_inline_citation (`assistant_ui_elements_inline_citation`)

Class: Community::AssistantUiElementsInlineCitation::Component - BEM block `community-assistant_ui_elements_inline_citation`.
- `kind:` (symbol) - one of paragraph|citation, default "paragraph" - paragraph (InlineCitation) or citation (Citation).
- `index:` (integer) - default 0 - kind: :citation, the source's zero-based position; the chip shows index + 1.
- `open:` (boolean) - default false - kind: :citation, renders the card already open (the hover card's open:).
- `source:` (any) - default {} - kind: :citation, { domain:, title:, snippet:, url:, published_at: } (domain falls back to the url's host).
- PART `assistant-ui-elements-inline-citation` - kind: :paragraph, the cited paragraph
- PART `assistant-ui-elements-inline-citation-citation` - kind: :citation, the span around the hover card and its chip (the chip itself keeps Poetry's hover-card-trigger slot)
- PART `assistant-ui-elements-inline-citation-card` - The preview body inside the hover card's panel
- PART `assistant-ui-elements-inline-citation-meta` - The domain and date row, only when either exists
- PART `assistant-ui-elements-inline-citation-initial` - The domain's first letter in a small box
- PART `assistant-ui-elements-inline-citation-domain` - The source's domain
- PART `assistant-ui-elements-inline-citation-date` - The publication month, en-US (Dec 2024)
- PART `assistant-ui-elements-inline-citation-title` - The source's title
- PART `assistant-ui-elements-inline-citation-snippet` - The source's snippet
- PART `assistant-ui-elements-inline-citation-open` - The Open source link, only for a safe url
- RULE: kind: :paragraph (default) wraps the cited prose; put each kind: :citation chip right after its word, no space.
- RULE: source: is { domain:, title:, snippet:, url:, published_at: }; title and snippet are required, url goes through safe_href.
- RULE: Give a source its url: whenever you have one: the chip is then the link to it, the only way a keyboard or a touch opens the source.
