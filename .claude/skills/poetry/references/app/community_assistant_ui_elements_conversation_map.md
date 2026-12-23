# community_assistant_ui_elements_conversation_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_conversation_map (`assistant_ui_elements_conversation_map`)

Class: Community::AssistantUiElementsConversationMap::Component - BEM block `community-assistant_ui_elements_conversation_map`.
- `active_id:` (string) - The id of the turn the reader is on.
- `entries:` (any) - default [] - The turns, in order: [{id:, title:, preview:}].
- `side:` (symbol) - one of right|left, default "right" - Where the card opens: right or left.
- `visible_ids:` (any) - default [] - The ids of the turns on screen.
- PART `assistant-ui-elements-conversation-map` - The nav rail holding the ticks
- PART `assistant-ui-elements-conversation-map-tick` - One turn's button, with its bar inside | states: data-active (the active turn); data-in-view (the active turn or one on screen)
- PART `assistant-ui-elements-conversation-map-card` - The hover card's title and preview
- WIRING root: `community--assistant-ui-elements-conversation-map` registers; actions keydown on keydown, focusIn on focusin, focusOut on focusout, select on click
- RULE: entries: is [{id:, title:, preview:}] in thread order; a tick's click scrolls #message_<id> into view.
- RULE: active_id: and visible_ids: are the host's view of the thread; update them with a Turbo Stream or morph.
