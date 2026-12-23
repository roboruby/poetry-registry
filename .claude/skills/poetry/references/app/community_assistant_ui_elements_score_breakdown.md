# community_assistant_ui_elements_score_breakdown - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_score_breakdown (`assistant_ui_elements_score_breakdown`)

Class: Community::AssistantUiElementsScoreBreakdown::Component - BEM block `community-assistant_ui_elements_score_breakdown`.
- `criteria:` (any) - default [] - Rows {label:, score:, weight:, note:}.
- `id:` (string) - default nil - DOM id of the root, for re-rendering by id.
- `out_of:` (any) - default 10 - The score the total is out of.
- `total:` (any) - default 0 - The total score.
- `verdict:` (string) - default "" - The verdict pill text.
- `visible_count:` (any) - default 0 - How many criteria show.
- PART `assistant-ui-elements-score-breakdown` - The breakdown root
- PART `assistant-ui-elements-score-breakdown-total` - The total
- PART `assistant-ui-elements-score-breakdown-out-of` - The out-of figure
- PART `assistant-ui-elements-score-breakdown-verdict` - The verdict pill
- PART `assistant-ui-elements-score-breakdown-criteria` - The criteria list
- PART `assistant-ui-elements-score-breakdown-criterion` - One criterion row
- PART `assistant-ui-elements-score-breakdown-label` - A criterion label
- PART `assistant-ui-elements-score-breakdown-weight` - A criterion weight
- PART `assistant-ui-elements-score-breakdown-score` - A criterion score
- PART `assistant-ui-elements-score-breakdown-meter` - A score meter
- PART `assistant-ui-elements-score-breakdown-meter-fill` - A meter fill
- PART `assistant-ui-elements-score-breakdown-note` - A criterion note
- RULE: criteria: are hashes {label:, score:, weight:, note:}; note is optional.
- RULE: visible_count: criteria show; re-render the root by id: with a larger count as each arrives.
- RULE: The verdict pill tone follows total / out_of: >= 0.75 good, >= 0.5 fair, else poor (data-tone).
