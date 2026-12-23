# community_tool_ui_message_draft - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_message_draft (`tool_ui_message_draft`)

Class: Community::ToolUiMessageDraft::Component - BEM block `community-tool_ui_message_draft`.
- `bcc:` (any) - default [] - Bcc recipients, a list of strings, shown muted.
- `body:` (string) - required - The message text; line breaks are kept.
- `cc:` (any) - default [] - Cc recipients, a list of strings.
- `channel:` (symbol) - one of email|slack, default "email" - email or slack.
- `from:` (string) - The email's sender.
- `outcome:` (string) - one of sent|cancelled - sent renders the sent receipt; cancelled renders nothing.
- `sent_at:` (any) - When it was sent, a Time, for the receipt; now by default.
- `subject:` (string) - The email's subject, its title.
- `target:` (any) - default {} - The Slack destination: { type: "channel" or "dm", name:, member_count: }.
- `to:` (any) - default [] - The email's recipients, a list of strings; three show, then +n more.
- `undo_grace_period:` (integer) - default 5000 - Milliseconds Undo stays open after Send.
- PART `tool-ui-message-draft` - The article root; data-state is review, sending or sent
- PART `tool-ui-message-draft-card` - The bordered card holding the header and the body
- PART `tool-ui-message-draft-body` - The message text, clamped until Read more
- PART `tool-ui-message-draft-actions` - Cancel and Send, the undo countdown, or the sent receipt
- WIRING root: `community--tool-ui-message-draft` registers; actions escape on keydown.esc
- WIRING body: `community--tool-ui-message-draft` targets body
- WIRING fade: `community--tool-ui-message-draft` targets fade
- WIRING expand: `community--tool-ui-message-draft` actions toggle on click; targets expand
- WIRING more: `community--tool-ui-message-draft` targets more
- WIRING less: `community--tool-ui-message-draft` targets less
- WIRING chevron: `community--tool-ui-message-draft` targets chevron
- WIRING review: `community--tool-ui-message-draft` targets review
- WIRING sending: `community--tool-ui-message-draft` targets sending
- WIRING countdown: `community--tool-ui-message-draft` targets countdown
- WIRING sent: `community--tool-ui-message-draft` targets sent
- WIRING sent_time: `community--tool-ui-message-draft` targets time
- WIRING cancel: `community--tool-ui-message-draft` actions cancel on click
- WIRING send_button: `community--tool-ui-message-draft` actions start on click
- WIRING undo: `community--tool-ui-message-draft` actions undo on click; targets undo
- RULE: Send only dispatches community--tool-ui-message-draft:send once the undo countdown ends; the host page delivers the message.
- RULE: channel: :email needs subject: and to:; channel: :slack needs target: { type: "channel" or "dm", name:, member_count: }.
