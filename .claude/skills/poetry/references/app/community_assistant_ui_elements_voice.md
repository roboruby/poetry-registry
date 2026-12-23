# community_assistant_ui_elements_voice - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_voice (`assistant_ui_elements_voice`)

Class: Community::AssistantUiElementsVoice::Component - BEM block `community-assistant_ui_elements_voice`.
- `state:` (string) - default "idle" - The session state: idle, connecting, listening, speaking or muted.
- `variant:` (string) - default "default" - The palette: default (grey), blue, violet or emerald.
- `volume:` (float) - default 0.0 - The audio level, 0 to 1; adds speed, turbulence and glow.
- PART `assistant-ui-elements-voice` - The root (role=img), sized by class: | states: data-state=idle|connecting|listening|speaking|muted (always - the session state); data-variant=default|blue|violet|emerald (always - the palette); data-live=true (once the shader has drawn a frame)
- PART `assistant-ui-elements-voice-fallback` - The static CSS orb shown until the shader draws
- PART `assistant-ui-elements-voice-canvas` - The canvas the shader draws on
- WIRING root: `community--assistant-ui-elements-voice` registers; values state, volume, variant
- WIRING canvas: `community--assistant-ui-elements-voice` targets canvas
- RULE: state: is idle, connecting, listening, speaking or muted; variant: is default, blue, violet or emerald.
- RULE: volume: is 0 to 1 (clamped). Change the state with a Turbo Stream replace or morph, or by writing the root's data-community--assistant-ui-elements-voice-state-value; the orb eases to it.
- RULE: It is size-16 by default; class: sets another size (size-32).
