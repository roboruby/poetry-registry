# community_assistant_ui_elements_number_ticker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_number_ticker (`assistant_ui_elements_number_ticker`)

Class: Community::AssistantUiElementsNumberTicker::Component - BEM block `community-assistant_ui_elements_number_ticker`.
- `label:` (string) - default "" - Caption under the number.
- `value:` (any) - default 0 - The number shown.
- PART `assistant-ui-elements-number-ticker` - The ticker root
- PART `assistant-ui-elements-number-ticker-number` - The row of digits
- PART `assistant-ui-elements-number-ticker-window` - One digit's window
- PART `assistant-ui-elements-number-ticker-column` - The sliding column of 0 to 9
- PART `assistant-ui-elements-number-ticker-char` - A comma, dot or minus
- PART `assistant-ui-elements-number-ticker-label` - The caption
- RULE: value: is formatted like JavaScript's toLocaleString('en-US'): grouping commas, at most three decimals, trailing zeros dropped.
