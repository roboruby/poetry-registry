# community_astryx_component_chat_tool_calls - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_tool_calls (`astryx_component_chat_tool_calls`)

Class: Community::AstryxComponentChatToolCalls::Component - BEM block `community-astryx_component_chat_tool_calls`.
- `calls:` (any) - required - The tool calls, an array of hashes: name:, status:, target:, duration:, node:, additions:, deletions:, stats:, error_message:, result_detail:.
- `expanded:` (boolean) - default false - Starts a group of several calls open.
- `label:` (string) - The open group's header in place of "N tool calls".
- PART `astryx-component-chat-tool-calls` - The column holding one call's row, or a group of several
- PART `astryx-component-chat-tool-calls-group` - Several calls: a collapsible holding the header and the list | states: data-open (the list is open); data-closed (the list is closed)
- PART `astryx-component-chat-tool-calls-list` - The rows of a group, inside the collapsible's panel
- PART `astryx-component-chat-tool-calls-call` - A call with result detail: a collapsible holding its row and its detail | states: data-open (the detail is shown); data-closed (the detail is hidden)
- PART `astryx-component-chat-tool-calls-row` - One call's row (a call with detail has its button instead)
- PART `astryx-component-chat-tool-calls-status` - The status icon or spinner, with the status read out | states: data-status=pending|running|complete|error (always)
- PART `astryx-component-chat-tool-calls-name` - The tool's name, in monospace, cut with an ellipsis
- PART `astryx-component-chat-tool-calls-node-label` - The node badge's label
- PART `astryx-component-chat-tool-calls-target` - What the call acted on, cut with an ellipsis
- PART `astryx-component-chat-tool-calls-stats` - The additions, the deletions and the free stats
- PART `astryx-component-chat-tool-calls-additions` - The count added, in the success colour
- PART `astryx-component-chat-tool-calls-deletions` - The count removed, in the error colour
- PART `astryx-component-chat-tool-calls-duration` - How long a complete call took
- PART `astryx-component-chat-tool-calls-group-icon` - The open header's wrench
- PART `astryx-component-chat-tool-calls-label` - The open header's words: "N tool calls" or label:
- PART `astryx-component-chat-tool-calls-count` - The closed header's wrench and count
- PART `astryx-component-chat-tool-calls-count-number` - The number of calls
- PART `astryx-component-chat-tool-calls-chevron` - The chevron at the end of the header, or of a row with detail; it turns a half turn while open
- RULE: calls: is an array of hashes, one per tool call: name:, status: (pending, running, complete - the default - or error), target:, duration: (shown once complete), node:, additions:, deletions:, stats:, error_message: and result_detail:.
- RULE: One call renders inline; several collapse into a header with the latest call and the count. expanded: true starts the group open; label: replaces "N tool calls" in the open header.
- RULE: result_detail: (a poetry_code_block of the diff or the output) makes the call's row a disclosure that shows it.
- RULE: Always pass status: for a call still running or failed: without it a call reads as complete.
