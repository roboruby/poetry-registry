# community_assistant_ui_elements_guardrail_notice - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_guardrail_notice (`assistant_ui_elements_guardrail_notice`)

Class: Community::AssistantUiElementsGuardrailNotice::Component - BEM block `community-assistant_ui_elements_guardrail_notice`.
- `alternatives:` (any) - default [] - Strings to offer instead.
- `explanation:` (string) - required - Why, in a sentence.
- `pick_url:` (string) - Where a chosen alternative posts; without it they are plain text.
- `policy:` (string) - required - The policy id, shown in mono.
- `title:` (string) - required - What was refused.
- PART `assistant-ui-elements-guardrail-notice` - The notice
- PART `assistant-ui-elements-guardrail-notice-icon` - The shield tile
- PART `assistant-ui-elements-guardrail-notice-title` - The title
- PART `assistant-ui-elements-guardrail-notice-policy` - The policy id
- PART `assistant-ui-elements-guardrail-notice-explanation` - The explanation
- PART `assistant-ui-elements-guardrail-notice-alternatives` - The alternatives column
- PART `assistant-ui-elements-guardrail-notice-alternative` - One alternative
- RULE: alternatives: is a list of strings; pick_url: makes each a submit button posting `alternative`.
