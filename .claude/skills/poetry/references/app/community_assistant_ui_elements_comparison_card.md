# community_assistant_ui_elements_comparison_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_comparison_card (`assistant_ui_elements_comparison_card`)

Class: Community::AssistantUiElementsComparisonCard::Component - BEM block `community-assistant_ui_elements_comparison_card`.
- `options:` (any) - default [] - List of { id:, name:, headline:, traits: [String or false] }.
- `reason:` (string) - A sentence arguing the pick.
- `recommended_id:` (string) - The id of the recommended option.
- `trait_labels:` (any) - default [] - List of trait names, one row each.
- PART `assistant-ui-elements-comparison-card-option` - One option column | states: data-recommended=true (false)
- PART `assistant-ui-elements-comparison-card-pick` - The pick marker
- PART `assistant-ui-elements-comparison-card-trait` - One trait row | states: data-absent=true (false)
- PART `assistant-ui-elements-comparison-card-reason` - The reason paragraph
