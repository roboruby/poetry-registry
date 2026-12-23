# community_assistant_ui_voice_conversation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_voice_conversation (`assistant_ui_voice_conversation`)

Class: Community::AssistantUiVoiceConversation::Component - BEM block `community-assistant_ui_voice_conversation`.
- `amplitude:` (float) - default 0.0 - Audio level, 0 to 1.
- `end_url:` (string) - default nil - POST target for ending the call.
- `id:` (string) - default nil - DOM id of the always-rendered wrapper.
- `messages:` (any) - default [] - The thread's messages {id:, role:, parts:, metadata:}.
- `mute_url:` (string) - default nil - POST target for the mute toggle.
- `session_start:` (integer) - default 0 - Index in messages where the current session began.
- `voice:` (any) - default nil - The voice session {status:, muted:, mode:}, or nil.
- PART `assistant-ui-voice-conversation` - The always-rendered wrapper
- RULE: voice: is nil or {status: "starting" | "running" | "ended", muted:, mode:}; the card shows only while starting or running.
- RULE: messages: is the thread; only turns with metadata modality "voice" at or after session_start: are shown, the last two.
- RULE: mute_url: posts muted=true|false (the new value); end_url: posts to end the call.
