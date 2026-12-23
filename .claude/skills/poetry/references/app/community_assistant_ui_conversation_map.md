# community_assistant_ui_conversation_map - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_conversation_map (`assistant_ui_conversation_map`)

Class: Community::AssistantUiConversationMap::Component - BEM block `community-assistant_ui_conversation_map`.
- `messages:` (any) - default [] - The thread's messages, in order.
- `side:` (symbol) - one of right|left, default "right" - Which side of the thread the rail sits on: right or left (the card opens toward the thread).
- `sticky:` (boolean) - default false - true places it as the original does: the first child inside the thread viewport, a zero-height strip stuck to its top with the rail laid over the thread's edge at the viewport's height.
- `viewport:` (string) - The DOM id of the thread's scroll viewport; defaults to the messages' nearest scrollable ancestor, else the page.
- PART `assistant-ui-conversation-map` - The gutter holding the rail, or the sticky strip; the controller's root | states: data-side (right or left); data-placement (gutter or sticky)
- PART `assistant-ui-conversation-map-rail` - With sticky: true, the rail's box over the thread's edge, as tall as the viewport
- WIRING root: `community--assistant-ui-conversation-map` registers; values members, viewport, active_bar, in_view_bar, rest_bar
- RULE: messages: is the thread in order, [{id:, role:, parts:, status:, attachments:}]; each message's root has DOM id message_<id>.
- RULE: Place it in a full-height gutter beside the thread viewport, or with sticky: true as the first child inside the viewport; the controller finds the viewport from the message elements.
