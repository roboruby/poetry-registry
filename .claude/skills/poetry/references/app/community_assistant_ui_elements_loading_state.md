# community_assistant_ui_elements_loading_state - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_loading_state (`assistant_ui_elements_loading_state`)

Class: Community::AssistantUiElementsLoadingState::Component - BEM block `community-assistant_ui_elements_loading_state`.
- `label:` (string) - required - The shimmering label under the grid.
- `tick:` (integer) - default 0 - Picks the frame painted on the server (the lit trio moves one step every 3 ticks).
- `variant:` (string) - default "dots" - Cell shape: dots, squares or rounded.
- PART `assistant-ui-elements-loading-state` - The root | states: data-variant=dots|squares|rounded (the cell shape)
- PART `assistant-ui-elements-loading-state-grid` - The 3x3 grid
- PART `assistant-ui-elements-loading-state-cell` - One cell | states: data-phase (0 to 8, its place in the cycle)
- RULE: The cycle runs in CSS; tick: only picks the frame painted on the server (offset = tick / 3).
- RULE: An unknown variant: falls back to dots.
