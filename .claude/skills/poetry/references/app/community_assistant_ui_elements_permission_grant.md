# community_assistant_ui_elements_permission_grant - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_permission_grant (`assistant_ui_elements_permission_grant`)

Class: Community::AssistantUiElementsPermissionGrant::Component - BEM block `community-assistant_ui_elements_permission_grant`.
- `capability:` (string) - required - What is being asked for.
- `grant_url:` (string) - Where the buttons post scope; without it a pending card shows a chip.
- `reach:` (any) - default [] - Strings: what the grant reaches.
- `requester:` (string) - required - Who is asking.
- `scope:` (string) - one of pending|session|always|denied, default "pending" - pending, session, always or denied.
- PART `assistant-ui-elements-permission-grant` - The card | states: data-scope=pending|session|always|denied (the scope)
- PART `assistant-ui-elements-permission-grant-icon` - The icon tile
- PART `assistant-ui-elements-permission-grant-capability` - The capability name
- PART `assistant-ui-elements-permission-grant-requester` - The requester line
- PART `assistant-ui-elements-permission-grant-reach` - The list of what the grant reaches
- PART `assistant-ui-elements-permission-grant-reach-item` - One reach line
- PART `assistant-ui-elements-permission-grant-actions` - The button row, or the chip once decided
- PART `assistant-ui-elements-permission-grant-deny` - The Deny button
- PART `assistant-ui-elements-permission-grant-session` - The This session button
- PART `assistant-ui-elements-permission-grant-always` - The Always button
- PART `assistant-ui-elements-permission-grant-pending` - The pending chip (no grant_url)
- PART `assistant-ui-elements-permission-grant-receipt` - The receipt chip (focusable)
- WIRING root: `community--assistant-ui-elements-permission-grant` registers; actions morphed on turbo:morph-element
- RULE: scope: is pending, session, always or denied; the server sets it.
- RULE: grant_url: draws one form whose buttons post scope=denied|session|always; without it a pending card shows a pending chip.
