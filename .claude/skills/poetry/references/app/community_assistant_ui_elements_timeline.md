# community_assistant_ui_elements_timeline - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_timeline (`assistant_ui_elements_timeline`)

Class: Community::AssistantUiElementsTimeline::Component - BEM block `community-assistant_ui_elements_timeline`.
- `events:` (any) - default [] - Events {id:, when:, time:, title:, detail:}, in order.
- `id:` (string) - default nil - DOM id of the root.
- `visible_count:` (any) - default 0 - How many events to show.
- PART `assistant-ui-elements-timeline` - The timeline root
- PART `assistant-ui-elements-timeline-event` - One event row (data-when)
- PART `assistant-ui-elements-timeline-time` - The event time
- PART `assistant-ui-elements-timeline-dot` - The status dot
- PART `assistant-ui-elements-timeline-line` - The line to the next event
- PART `assistant-ui-elements-timeline-title` - The event title
- PART `assistant-ui-elements-timeline-detail` - The event detail
- RULE: events: are hashes {id:, when:, time:, title:, detail:}; when is past, now or future; detail is optional.
- RULE: visible_count: shows the first n events (clamped); the last shown has no line below it.
