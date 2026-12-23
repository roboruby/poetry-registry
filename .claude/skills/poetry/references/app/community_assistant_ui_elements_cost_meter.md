# community_assistant_ui_elements_cost_meter - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_cost_meter (`assistant_ui_elements_cost_meter`)

Class: Community::AssistantUiElementsCostMeter::Component - BEM block `community-assistant_ui_elements_cost_meter`.
- `lines:` (any) - default [] - Per-model lines: { model:, input_tokens:, output_tokens:, cost:, share: }.
- `run_cost:` (string) - required - The run's cost, preformatted.
- `session_cost:` (string) - required - The session's cost, preformatted.
- PART `assistant-ui-elements-cost-meter` - The meter root
- PART `assistant-ui-elements-cost-meter-run` - The run cost
- PART `assistant-ui-elements-cost-meter-session` - The session cost, at the end of the header
- PART `assistant-ui-elements-cost-meter-bar` - The stacked share bar
- PART `assistant-ui-elements-cost-meter-segment` - One model's share, a meter
- PART `assistant-ui-elements-cost-meter-line` - One model's row
- PART `assistant-ui-elements-cost-meter-tokens` - A row's input and output token counts
- PART `assistant-ui-elements-cost-meter-cost` - A row's cost
- RULE: lines: is a list of { model:, input_tokens:, output_tokens:, cost:, share: } hashes; share is 0..1 and cost is a preformatted string.
- RULE: A line whose share rounds to 0 draws no segment in the bar but keeps its row.
