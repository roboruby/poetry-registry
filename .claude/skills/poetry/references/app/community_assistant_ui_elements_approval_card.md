# community_assistant_ui_elements_approval_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_approval_card (`assistant_ui_elements_approval_card`)

Class: Community::AssistantUiElementsApprovalCard::Component - BEM block `community-assistant_ui_elements_approval_card`.
- `variant:` (symbol) - one of default|destructive, default "default" - destructive for irreversible actions.
- `allow_once_label:` (string) - default "Allow once"
- `allow_once_url:` (string) - Where Allow once posts; without it the button is dropped.
- `always_allow_label:` (string) - default "Always allow"
- `always_allow_url:` (string) - Where Always allow posts; without it the button is dropped.
- `approval_id:` (string) - Posted as approval[id].
- `command:` (string) - The command, shown in a mono field.
- `deny_label:` (string) - default "Deny"
- `deny_url:` (string) - Where Deny posts; without it the button is dropped.
- `description:` (string) - A sentence of context, read as the group's description.
- `details:` (any) - default [] - Rows of [{label:, value:}].
- `icon:` (string) - default "terminal" - A lucide icon name for the tile.
- `state:` (string) - one of request|running|done|denied, default "request" - request, running, done or denied.
- `status_label:` (string) - Replaces the receipt's text.
- `subtitle:` (string) - The tool or source under the title.
- `title:` (string) - required - What the agent wants to do.
- `tool_call_id:` (string) - Posted as approval[tool_call_id].
- PART `assistant-ui-elements-approval-card` - The card (role group) | states: data-variant=default|destructive (the variant); data-state=request|running|done|denied (the state)
- PART `assistant-ui-elements-approval-card-actions` - The decision row, or the receipt once decided
- PART `assistant-ui-elements-approval-card-deny` - The Deny button
- PART `assistant-ui-elements-approval-card-always-allow` - The Always allow button
- PART `assistant-ui-elements-approval-card-allow-once` - The Allow once button
- PART `assistant-ui-elements-approval-card-receipt` - The receipt (role status, focusable)
- WIRING root: `community--assistant-ui-elements-approval-card` registers; actions morphed on turbo:morph-element
- RULE: state: is "request" (the decision buttons) or "running" | "done" | "denied" (a receipt); the server sets it.
- RULE: allow_once_url:, always_allow_url:, deny_url: each draw one button posting approval[approved] and approval[option_id] (allow-once, allow-always, reject-once), with approval[id] and approval[tool_call_id] when given.
- RULE: details: is [{label:, value:}]; icon: is a lucide name (default terminal).
