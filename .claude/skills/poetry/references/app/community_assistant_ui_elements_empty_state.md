# community_assistant_ui_elements_empty_state - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_empty_state (`assistant_ui_elements_empty_state`)

Class: Community::AssistantUiElementsEmptyState::Component - BEM block `community-assistant_ui_elements_empty_state`.
- `greeting:` (string) - required - The heading.
- `placeholder:` (string) - default "Ask anything" - The composer's muted placeholder.
- `send_url:` (string) - Where the composer's send button posts; none renders it disabled.
- `suggestions:` (any) - default [] - The pills, an array of {prompt:, title:, label:} hashes.
- `url:` (string) - Where a chosen suggestion posts, as the prompt param; none renders the pills disabled.
- PART `assistant-ui-elements-empty-state` - The centred column
- PART `assistant-ui-elements-empty-state-greeting` - The heading
- PART `assistant-ui-elements-empty-state-suggestions` - The wrapping row of pills
- PART `assistant-ui-elements-empty-state-suggestion` - One suggestion pill
- PART `assistant-ui-elements-empty-state-composer` - The pill-shaped composer
- PART `assistant-ui-elements-empty-state-placeholder` - The composer's placeholder
- PART `assistant-ui-elements-empty-state-send` - The send button
- RULE: suggestions: is an array of {prompt:, title:, label:} hashes; title: falls back to the prompt, label: is optional.
- RULE: A pill submits to url: with the prompt param; without url: the pills render disabled. send_url: is the composer's send button; without it the button is disabled.
