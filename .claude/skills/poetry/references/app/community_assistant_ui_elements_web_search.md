# community_assistant_ui_elements_web_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_web_search (`assistant_ui_elements_web_search`)

Class: Community::AssistantUiElementsWebSearch::Component - BEM block `community-assistant_ui_elements_web_search`.
- `id:` (string) - default nil - DOM id of the root, for a Turbo Stream replace.
- `query:` (string) - default "" - The search text shown in the chip.
- `results:` (any) - default [] - Results {title:, domain:}, in order.
- `searching:` (boolean) - default false - True while the search runs.
- `visible_results:` (integer) - default 0 - How many results to show.
- PART `assistant-ui-elements-web-search` - The root
- PART `assistant-ui-elements-web-search-query` - The query chip
- PART `assistant-ui-elements-web-search-status` - The status line
- PART `assistant-ui-elements-web-search-results` - The results list
- PART `assistant-ui-elements-web-search-result` - One result row
- PART `assistant-ui-elements-web-search-initial` - The domain's initial
- PART `assistant-ui-elements-web-search-title` - The result title
- PART `assistant-ui-elements-web-search-domain` - The result domain
- RULE: results: are hashes {title:, domain:}; only the first visible_results rows render (clamped to 0..results.size).
- RULE: searching: true shows the shimmering Searching label; false counts results: 'No sources found', 'Read 1 source' or 'Read N sources', of the whole list and not of the rows shown.
