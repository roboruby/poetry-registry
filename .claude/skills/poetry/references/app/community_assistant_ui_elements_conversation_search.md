# community_assistant_ui_elements_conversation_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_conversation_search (`assistant_ui_elements_conversation_search`)

Class: Community::AssistantUiElementsConversationSearch::Component - BEM block `community-assistant_ui_elements_conversation_search`.
- `active_index:` (integer) - default 0 - The match shown, clamped into range.
- `hits:` (any) - default [] - The matches: [{id:, before:, match:, after:, position:}].
- `query:` (string) - default "" - The search text the field shows.
- `url:` (string) - Where Enter in the field submits the query (GET, as q).
- PART `assistant-ui-elements-conversation-search` - The root
- PART `assistant-ui-elements-conversation-search-input` - The search field
- PART `assistant-ui-elements-conversation-search-count` - The match count
- PART `assistant-ui-elements-conversation-search-prev` - The Previous match button
- PART `assistant-ui-elements-conversation-search-next` - The Next match button
- PART `assistant-ui-elements-conversation-search-snippet` - One match's snippet | states: data-active (the shown snippet)
- PART `assistant-ui-elements-conversation-search-match` - The matched words
- PART `assistant-ui-elements-conversation-search-rail` - The rail of ticks
- PART `assistant-ui-elements-conversation-search-tick` - One match's tick | states: data-active (the active match)
- WIRING root: `community--assistant-ui-elements-conversation-search` registers; actions step on click
- RULE: hits: is [{id:, before:, match:, after:, position:}], position the percent down the conversation.
- RULE: Enter submits a GET with q to url:; the host re-renders the hits.
