# community_assistant_ui_elements_reasoning_effort - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_reasoning_effort (`assistant_ui_elements_reasoning_effort`)

Class: Community::AssistantUiElementsReasoningEffort::Component - BEM block `community-assistant_ui_elements_reasoning_effort`.
- `id:` (string) - default nil - DOM id of the root.
- `levels:` (any) - default [] - Effort levels {key:, label:, budget:}.
- `select_url:` (string) - default nil - POST target for choosing a level; absent renders display-only labels.
- `selected_key:` (string) - default nil - Key of the active level.
- `spent:` (any) - default 0 - Thinking budget spent.
- PART `assistant-ui-elements-reasoning-effort` - The root | states: data-spent (the spent amount)
- PART `assistant-ui-elements-reasoning-effort-header` - The title and total row
- PART `assistant-ui-elements-reasoning-effort-title` - The Thinking label
- PART `assistant-ui-elements-reasoning-effort-total` - The spent / budget text
- PART `assistant-ui-elements-reasoning-effort-levels` - The level row
- PART `assistant-ui-elements-reasoning-effort-level` - One level | states: data-key (the level key)
- PART `assistant-ui-elements-reasoning-effort-meter` - The progress track
- PART `assistant-ui-elements-reasoning-effort-meter-fill` - The progress fill
- WIRING root: `community--assistant-ui-elements-reasoning-effort` registers
- RULE: levels: are hashes {key:, label:, budget:}; selected_key: that matches none gives a budget of 0.
- RULE: select_url: absent renders labels (aria-current on the active one); present, one POST form with a submit button per level named key.
