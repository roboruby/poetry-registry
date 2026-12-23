# community_assistant_ui_elements_typing_indicator - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_typing_indicator (`assistant_ui_elements_typing_indicator`)

Class: Community::AssistantUiElementsTypingIndicator::Component - BEM block `community-assistant_ui_elements_typing_indicator`.
- `variant:` (string) - default "bubble" - "bubble" or "bare".
- PART `assistant-ui-elements-typing-indicator-dots` - The status row holding the dots (bubble variant)
- PART `assistant-ui-elements-typing-indicator-dot` - One dot
- RULE: variant: "bubble" (default, a paper pill) or "bare" (the dots row alone).
- RULE: The dots animate with CSS only; reduced motion leaves them still.
