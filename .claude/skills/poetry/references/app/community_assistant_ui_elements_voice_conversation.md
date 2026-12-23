# community_assistant_ui_elements_voice_conversation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_voice_conversation (`assistant_ui_elements_voice_conversation`)

Class: Community::AssistantUiElementsVoiceConversation::Component - BEM block `community-assistant_ui_elements_voice_conversation`.
- `amplitude:` (float) - default 0.0 - Audio level, clamped to 0..1.
- `end_url:` (string) - default nil - POST target for ending the call; absent disables it.
- `id:` (string) - default nil - DOM id of the root.
- `interrupt_url:` (string) - default nil - POST target for interrupting the assistant while it speaks.
- `mode:` (string) - default "connecting" - connecting, listening, thinking or speaking.
- `mute_url:` (string) - default nil - POST target for the mute toggle (field muted); absent disables it.
- `muted:` (boolean) - default false - Whether the microphone is off.
- `transcript:` (any) - default [] - Turns {id:, role:, text:}.
- PART `assistant-ui-elements-voice-conversation` - The call card
- PART `assistant-ui-elements-voice-conversation-orb` - The orb button
- PART `assistant-ui-elements-voice-conversation-halo` - The outer halo
- PART `assistant-ui-elements-voice-conversation-ring` - The middle ring
- PART `assistant-ui-elements-voice-conversation-core` - The core
- PART `assistant-ui-elements-voice-conversation-caption` - The mode caption
- PART `assistant-ui-elements-voice-conversation-hint` - The mode hint
- PART `assistant-ui-elements-voice-conversation-hint-muted` - The mic off hint
- PART `assistant-ui-elements-voice-conversation-transcript` - The transcript
- PART `assistant-ui-elements-voice-conversation-turn` - One turn
- PART `assistant-ui-elements-voice-conversation-mute` - The mute button
- PART `assistant-ui-elements-voice-conversation-end` - The end button
- RULE: mode is connecting, listening, thinking or speaking; transcript: is [{id:, role: "user" | "assistant", text:}].
- RULE: Each control is a POST form to its url (mute_url: sends muted=true|false, the new value) and a disabled button without one.
- RULE: The orb scales with the CSS property --community-assistant-ui-elements-voice-conversation-level (0 to 1) on the root; a host's audio meter may write it live.
