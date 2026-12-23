# community_assistant_ui_sources - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_sources (`assistant_ui_sources`)

Class: Community::AssistantUiSources::Component - BEM block `community-assistant_ui_sources`.
- `size:` (symbol) - one of sm|default|lg, default "default" - A url chip's padding: sm, default or lg (lg also sets text-sm).
- `variant:` (symbol) - one of outline|secondary|muted|ghost|info|warning|success|destructive, default "outline" - A url chip's look: outline, secondary, muted, ghost, info, warning, success or destructive.
- `favicon_url:` (any) - default nil - The favicon address: a string with %{domain}, or a lambda taking the domain. Without it nothing is fetched.
- `part:` (any) - required - The source part, a hash with symbol or string keys.
- PART `assistant-ui-sources` - A url source's link (a span when the url is unsafe), or the content span inside a document badge | states: data-source-type=url|document (the part's source_type)
- PART `assistant-ui-sources-icon` - The site's favicon, when favicon_url: is passed
- PART `assistant-ui-sources-icon-fallback` - The domain's first letter, shown when there is no favicon
- PART `assistant-ui-sources-title` - The title, truncated
- PART `assistant-ui-sources-document-icon` - A document source's file icon
- WIRING root (if favicon?): `community--assistant-ui-sources` registers
- WIRING icon: `community--assistant-ui-sources` actions failed on error; targets icon
- WIRING fallback_template: `community--assistant-ui-sources` targets fallback
- RULE: part: is a source part hash {id:, type: "source", source_type: "url" | "document", url:, title:}, symbol or string keys; a url source needs url:, and its href passes through safe_href (an unsafe url renders a span, no link).
- RULE: No favicon is fetched by default: the icon is the domain's first letter. favicon_url: opts in, a format string with %{domain} (DUCKDUCKGO_FAVICON_URL is one) or a lambda taking the domain; a failed favicon is replaced by the letter. Host attributes (target:, rel:, data-*) land on a url source's link.
