# community_assistant_ui_elements_retrieval_chunks - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_retrieval_chunks (`assistant_ui_elements_retrieval_chunks`)

Class: Community::AssistantUiElementsRetrievalChunks::Component - BEM block `community-assistant_ui_elements_retrieval_chunks`.
- `chunks:` (any) - default [] - List of { id:, source:, locator:, score:, text: }; score is 0 to 1.
- `id:` (string) - The root's DOM id; each chunk takes <id>_chunk_<chunk id>.
- `query:` (string) - required - The query the retrieval ran.
- `searching:` (boolean) - default false - Shows a shimmering Retrieving instead of the passage count.
- `visible_count:` (integer) - default 0 - How many chunks to show.
- PART `assistant-ui-elements-retrieval-chunks` - The root
- PART `assistant-ui-elements-retrieval-chunks-query` - The query pill
- PART `assistant-ui-elements-retrieval-chunks-status` - The count line or Retrieving
- PART `assistant-ui-elements-retrieval-chunks-chunks` - The list of passages
- PART `assistant-ui-elements-retrieval-chunks-chunk` - One passage
- PART `assistant-ui-elements-retrieval-chunks-source` - A passage's source
- PART `assistant-ui-elements-retrieval-chunks-locator` - A passage's locator
- PART `assistant-ui-elements-retrieval-chunks-score` - A passage's score; data-high at 0.8 or more
- PART `assistant-ui-elements-retrieval-chunks-text` - A passage's text
- PART `assistant-ui-elements-retrieval-chunks-meter` - A passage's relevance track
- PART `assistant-ui-elements-retrieval-chunks-meter-fill` - A passage's relevance fill
