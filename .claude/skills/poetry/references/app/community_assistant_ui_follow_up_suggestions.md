# community_assistant_ui_follow_up_suggestions - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_follow_up_suggestions (`assistant_ui_follow_up_suggestions`)

Class: Community::AssistantUiFollowUpSuggestions::Component - BEM block `community-assistant_ui_follow_up_suggestions`.
- `suggestions:` (any) - default [] - The chips, an array of {prompt:, title:, label:} hashes.
- `url:` (string) - required - Where a chosen prompt posts, as the prompt param.
- PART `assistant-ui-follow-up-suggestions` - The horizontal scroller whose edges fade while chips hide behind them | states: data-fade-left=true (chips are hidden past the left edge); data-fade-right=true (chips are hidden past the right edge)
- PART `assistant-ui-follow-up-suggestions-row` - The form holding the chips in one centred row
- PART `assistant-ui-follow-up-suggestions-chip` - One suggestion's submit button
- PART `assistant-ui-follow-up-suggestions-label` - A chip's muted label after its title
- WIRING root: `community--assistant-ui-follow-up-suggestions` registers; actions update on scroll
- RULE: suggestions: is an array of {prompt:, title:, label:} hashes; title: falls back to the prompt, label: is optional.
- RULE: A chip submits the form to url: with the chosen prompt in the prompt param. Do not render it while the thread is running or empty.
