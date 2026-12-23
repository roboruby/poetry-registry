# community_assistant_ui_elements_stopped_run - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_stopped_run (`assistant_ui_elements_stopped_run`)

Class: Community::AssistantUiElementsStoppedRun::Component - BEM block `community-assistant_ui_elements_stopped_run`.
- `continue_url:` (string) - default nil - POST target for Continue; absent renders a plain button.
- `discard_url:` (string) - default nil - POST target for Discard; absent renders a plain button.
- `id:` (string) - default nil - DOM id of the root (the message's, e.g. message_m1).
- `reason:` (string) - default "" - Why it stopped, shown in the chip.
- `words:` (any) - default [] - The words written before the stop.
- PART `assistant-ui-elements-stopped-run` - The root
- PART `assistant-ui-elements-stopped-run-text` - The written text
- PART `assistant-ui-elements-stopped-run-caret` - The caret
- PART `assistant-ui-elements-stopped-run-reason` - The reason chip
- PART `assistant-ui-elements-stopped-run-actions` - The button row
- PART `assistant-ui-elements-stopped-run-continue` - The Continue button
- PART `assistant-ui-elements-stopped-run-discard` - The Discard button
- RULE: words: array of strings, joined with single spaces.
- RULE: continue_url: / discard_url: absent renders the button without a form.
