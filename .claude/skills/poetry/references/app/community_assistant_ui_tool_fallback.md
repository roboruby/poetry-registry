# community_assistant_ui_tool_fallback - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_tool_fallback (`assistant_ui_tool_fallback`)

Class: Community::AssistantUiToolFallback::Component - BEM block `community-assistant_ui_tool_fallback`.
- `answer_url:` (string) - Where answers post (questions, a typed answer); defaults to approval_url:.
- `approval_error:` (string) - A message shown under the controls when the host refused the last response.
- `approval_url:` (string) - Where a decision posts (Allow, Deny, an option, a note, Dismiss).
- `now:` (integer) - The time a running call's run time is measured against, in epoch ms; set, it renders that text and does not tick (defaults to the clock).
- `open:` (any) - Server-renders the panel open or closed; by default it opens while the call requires action.
- `part:` (any) - required - The tool-call part, a hash with symbol or string keys.
- PART `assistant-ui-tool-fallback` - The disclosure root; "part_<id>" when the part has an id | states: data-status=running|requires-action|complete|error (the call's status)
- PART `assistant-ui-tool-fallback-trigger` - The status line that opens the panel (the Collapsible's trigger)
- PART `assistant-ui-tool-fallback-duration` - The run time; ticks every second while the call runs with timing: and no now:
- PART `assistant-ui-tool-fallback-error` - The error or cancel reason
- PART `assistant-ui-tool-fallback-args` - The arguments, pretty-printed
- PART `assistant-ui-tool-fallback-approval` - The pending request's controls | states: data-mode=prompt|questions|options|question|decide (what the request asks)
- PART `assistant-ui-tool-fallback-confirm` - An option's confirm step, shown in place of the options
- PART `assistant-ui-tool-fallback-receipt` - The settled request | states: data-outcome=allowed|refused|closed (how it settled)
- PART `assistant-ui-tool-fallback-result` - The result, pretty-printed
- WIRING approval: `community--assistant-ui-tool-fallback` registers
- WIRING trigger: `community--assistant-ui-tool-fallback` registers; values started_at (if ticking?)
- RULE: part: is a tool-call part hash, symbol or string keys; status is "running", "requires-action", "complete" or "error" (reason: "cancelled" reads as cancelled, error: is the message); the run time is timing: {started_at:, completed_at:} in epoch ms (ticking while the call runs, unless now: fixes the clock), or elapsed_ms:.
- RULE: approval: {id:, prompt:, display:, dismissible:, allow_freeform:, options: [{id:, kind:, label:, description:, confirm:, grants:}], questions: [...]} renders the controls; approved:/resolution: settle it into a receipt.
- RULE: Decisions post to approval_url:, answers (questions, text) to answer_url: (defaults to approval_url:), as approval[...] params with approval[tool_call_id]; with neither URL only the prompt shows.
