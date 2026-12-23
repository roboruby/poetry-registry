# community_assistant_ui_voice - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_voice (`assistant_ui_voice`)

Class: Community::AssistantUiVoice::Component - BEM block `community-assistant_ui_voice`.
- `connect_url:` (string) - Where Connect posts.
- `disconnect_url:` (string) - Where Disconnect posts.
- `id:` (string) - The bar's DOM id, for a Turbo Stream to replace.
- `mute_url:` (string) - Where Mute posts.
- `orb:` (boolean) - default false - Render the voice orb instead of the bar.
- `thread_running:` (boolean) - default false - The thread is running or awaiting action: Connect is disabled.
- `unmute_url:` (string) - Where Unmute posts.
- `variant:` (string) - default "default" - The orb palette: default, blue, violet or emerald.
- `voice:` (any) - The session: nil or {status:, muted:, mode:}.
- `volume:` (float) - default 0.0 - The orb's audio level, 0 to 1.
- PART `assistant-ui-voice` - The bar's root; data-status, data-muted, data-mode and data-state carry the session
- PART `assistant-ui-voice-dot` - The status dot
- PART `assistant-ui-voice-connect` - The Connect region
- PART `assistant-ui-voice-connecting` - The Connecting... label
- PART `assistant-ui-voice-mute` - The Mute region
- PART `assistant-ui-voice-unmute` - The Unmute region
- PART `assistant-ui-voice-disconnect` - The Disconnect region
- PART `assistant-ui-voice-orb` - The wrapper around the orb
- WIRING root: `community--assistant-ui-voice` registers
- RULE: voice: is nil or {status: 'starting'|'running'|'ended', muted: bool, mode: 'listening'|'speaking'}; the host owns it.
- RULE: Each action is a form to connect_url:, mute_url:, unmute_url: or disconnect_url:; replace the bar by its id: with a Turbo Stream to settle.
- RULE: orb: true renders the voice orb for the same session instead of the bar.
