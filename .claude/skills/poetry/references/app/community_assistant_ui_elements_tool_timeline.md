# community_assistant_ui_elements_tool_timeline - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_tool_timeline (`assistant_ui_elements_tool_timeline`)

Class: Community::AssistantUiElementsToolTimeline::Component - BEM block `community-assistant_ui_elements_tool_timeline`.
- `active_label:` (string) - default "" - The shimmering label while streaming, e.g. "Working".
- `id:` (string) - The root DOM id, for a Turbo Stream to target.
- `open:` (boolean) - default false - The timeline starts open.
- `resting_label:` (string) - default "" - The label once streaming ends, e.g. "Worked for 18s".
- `stats:` (any) - default [] - File stats, hashes {file:, added:, removed:}.
- `steps:` (any) - default [] - The steps, hashes {id:, verb:, chip:, icon:}.
- `streaming:` (boolean) - default false - The assistant is still working.
- `visible_steps:` (integer) - default 0 - How many of the steps show.
- PART `assistant-ui-elements-tool-timeline` - The root | states: data-streaming (true while streaming)
- PART `assistant-ui-elements-tool-timeline-trigger` - The disclosure button
- PART `assistant-ui-elements-tool-timeline-chevron` - The chevron
- PART `assistant-ui-elements-tool-timeline-label` - The swap label
- PART `assistant-ui-elements-tool-timeline-steps` - The step list
- PART `assistant-ui-elements-tool-timeline-step` - One step | states: data-active (the step being run)
- PART `assistant-ui-elements-tool-timeline-step-icon` - A step's icon
- PART `assistant-ui-elements-tool-timeline-chip` - A step's chip
- PART `assistant-ui-elements-tool-timeline-stats` - The stats row
- PART `assistant-ui-elements-tool-timeline-stat` - One file's stat
- PART `assistant-ui-elements-tool-timeline-added` - Added lines
- PART `assistant-ui-elements-tool-timeline-removed` - Removed lines
- RULE: steps: is [{id:, verb:, chip:, icon:}] with icon a lucide name; visible_steps: how many show. Re-render by its id as visible_steps grows.
- RULE: streaming: true shimmers active_label and the last visible step; false shows resting_label:.
- RULE: stats: is [{file:, added:, removed:}]; open: is the starting state only.
