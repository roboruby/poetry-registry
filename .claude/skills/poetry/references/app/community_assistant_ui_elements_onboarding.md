# community_assistant_ui_elements_onboarding - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_onboarding (`assistant_ui_elements_onboarding`)

Class: Community::AssistantUiElementsOnboarding::Component - BEM block `community-assistant_ui_elements_onboarding`.
- `index:` (any) - default 0 - Current step, clamped into range.
- `next_url:` (string) - default nil - POST target for Next/Start; absent leaves the button inert.
- `skip_url:` (string) - default nil - POST target for Skip; absent leaves the button inert.
- `steps:` (any) - default [] - Steps {title:, body:, example:}.
- PART `assistant-ui-elements-onboarding` - The card root
- PART `assistant-ui-elements-onboarding-step` - The current step
- PART `assistant-ui-elements-onboarding-counter` - The n of total counter
- PART `assistant-ui-elements-onboarding-title` - The step title
- PART `assistant-ui-elements-onboarding-body` - The step body
- PART `assistant-ui-elements-onboarding-example` - The example field
- PART `assistant-ui-elements-onboarding-dots` - The progress dots
- PART `assistant-ui-elements-onboarding-dot` - One progress dot
- PART `assistant-ui-elements-onboarding-skip` - The Skip button
- PART `assistant-ui-elements-onboarding-next` - The Next or Start button
- RULE: steps: are hashes {title:, body:, example:}; empty steps render nothing.
- RULE: next_url:/skip_url: absent render the button inert (type=button); present, each is a POST form with a hidden step.
