# community_tool_ui_citation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_citation (`tool_ui_citation`)

Class: Community::ToolUiCitation::Component - BEM block `community-tool_ui_citation`.
- `variant:` (symbol) - one of default|inline|stacked, default "default" - default: a card per source; inline: domain chips with a hover preview; stacked: favicons and a count.
- `citations:` (any) - required - The sources, an array of hashes (see the rules).
- `locale:` (string) - default "en-US" - The sources' language, for lang and the date.
- `max_visible:` (integer) - Shows this many and lists the rest behind +N more (default and inline).
- PART `tool-ui-citation` - The list root, laid out by the variant
- PART `tool-ui-citation-card` - One source as a card (default)
- PART `tool-ui-citation-stack` - The favicons and the count that open the list (stacked)
- RULE: citations: is an array of hashes: href: and title: required; snippet:, domain:, favicon:, author:, published_at: (ISO 8601), type: (webpage, document, article, api, code, other) and locale: optional.
- RULE: domain: defaults to the href's host without www; a favicon: URL replaces the type icon.
