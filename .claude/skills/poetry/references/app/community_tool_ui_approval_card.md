# community_tool_ui_approval_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_approval_card (`tool_ui_approval_card`)

Class: Community::ToolUiApprovalCard::Component - BEM block `community-tool_ui_approval_card`.
- `cancel_label:` (string) - default "Deny" - The deny button's text.
- `choice:` (string) - one of approved|denied - approved or denied: renders the receipt instead of the question.
- `confirm_label:` (string) - default "Approve" - The approve button's text.
- `description:` (string) - A line of explanation under the title.
- `icon:` (string) - A lucide icon name shown beside the title, such as shield-check.
- `metadata:` (any) - default [] - Details as a list of { key:, value: } hashes.
- `title:` (string) - required - What is being asked.
- `variant:` (symbol) - one of default|destructive, default "default" - default or destructive.
- PART `tool-ui-approval-card` - The root holding the question and its receipt
- PART `tool-ui-approval-card-card` - The question: icon, title, description, details and the buttons
- PART `tool-ui-approval-card-receipt` - The one-line receipt shown once decided
- WIRING root: `community--tool-ui-approval-card` registers; actions escape on keydown.esc
- WIRING card: `community--tool-ui-approval-card` targets card
- WIRING receipt: `community--tool-ui-approval-card` targets receipt
- WIRING receipt_approved: `community--tool-ui-approval-card` targets approved
- WIRING receipt_denied: `community--tool-ui-approval-card` targets denied
- WIRING receipt_label: `community--tool-ui-approval-card` targets label
- WIRING deny: `community--tool-ui-approval-card` actions cancel on click
- WIRING approve: `community--tool-ui-approval-card` actions confirm on click
- RULE: Approve and Deny only dispatch community--tool-ui-approval-card:confirm and :cancel; the host page performs the action.
- RULE: icon: is a lucide name such as shield-check; metadata: is a list of { key:, value: } hashes.
