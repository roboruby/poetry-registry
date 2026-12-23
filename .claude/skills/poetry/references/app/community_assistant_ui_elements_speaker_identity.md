# community_assistant_ui_elements_speaker_identity - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_speaker_identity (`assistant_ui_elements_speaker_identity`)

Class: Community::AssistantUiElementsSpeakerIdentity::Component - BEM block `community-assistant_ui_elements_speaker_identity`.
- `turns:` (any) - default [] - Turns {id:, kind:, name:, detail:, text:}, in order.
- PART `assistant-ui-elements-speaker-identity` - The transcript root
- PART `assistant-ui-elements-speaker-identity-turn` - A turn row | states: data-kind=user|agent|subagent|tool (the speaker's kind)
- PART `assistant-ui-elements-speaker-identity-avatar` - The speaker's avatar
- PART `assistant-ui-elements-speaker-identity-name` - The speaker's name
- PART `assistant-ui-elements-speaker-identity-detail` - The speaker's detail
- PART `assistant-ui-elements-speaker-identity-text` - The turn's text
- RULE: turns: are hashes {id:, kind:, name:, detail:, text:}; kind is the string user, agent, subagent or tool; detail is optional.
- RULE: Each row's DOM id is turn_<id>.
