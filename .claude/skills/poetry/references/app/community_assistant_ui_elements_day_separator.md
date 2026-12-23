# community_assistant_ui_elements_day_separator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_day_separator (`assistant_ui_elements_day_separator`)

Class: Community::AssistantUiElementsDaySeparator::Component - BEM block `community-assistant_ui_elements_day_separator`.
- `messages:` (any) - default [] - Dated messages {id:, day:, time:, role:, text:}, in order.
- PART `assistant-ui-elements-day-separator` - The thread root
- PART `assistant-ui-elements-day-separator-day` - A day rule
- PART `assistant-ui-elements-day-separator-message` - A message row | states: data-role=user|assistant (the message's role)
- PART `assistant-ui-elements-day-separator-text` - The message text
- PART `assistant-ui-elements-day-separator-time` - The message time
- RULE: messages: are hashes {id:, day:, time:, role:, text:}; role is the string user or assistant.
- RULE: A day rule renders before a message only when its day differs from the previous message's day.
- RULE: Each row's DOM id is message_<id>.
