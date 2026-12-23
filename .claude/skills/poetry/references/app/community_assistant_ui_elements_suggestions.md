# community_assistant_ui_elements_suggestions - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_suggestions (`assistant_ui_elements_suggestions`)

Class: Community::AssistantUiElementsSuggestions::Component - BEM block `community-assistant_ui_elements_suggestions`.
- `variant:` (symbol) - one of pills|list, default "pills" - pills or list.
- `cycle:` (integer) - default 0 - Written to data-cycle; re-render to replay the entrance.
- `id:` (string) - default nil - DOM id of the root.
- `selected:` (string) - default nil - The suggestion shown as pressed, or nil.
- `suggestion_url:` (string) - default nil - POST target for a pick; absent renders display-only buttons.
- `suggestions:` (any) - default [] - The suggestion strings, in order.
- PART `assistant-ui-elements-suggestions` - The suggestions root
- PART `assistant-ui-elements-suggestions-suggestion` - One suggestion button
- RULE: suggestions: is an array of strings, not {prompt:, title:, label:} hashes.
- RULE: suggestion_url: absent renders plain type=button buttons; present, one form POSTs name=suggestion with the chosen text.
- RULE: cycle: only lands on data-cycle; re-render the component to replay the entrance.
