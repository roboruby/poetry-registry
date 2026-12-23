# community_assistant_ui_elements_map_answer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_map_answer (`assistant_ui_elements_map_answer`)

Class: Community::AssistantUiElementsMapAnswer::Component - BEM block `community-assistant_ui_elements_map_answer`.
- `active_id:` (string) - The id of the marked place.
- `pins:` (any) - default [] - [{id:, label:, detail:, x:, y:}], x and y 0 to 100.
- `route:` (boolean) - default false - Draw a dashed line through the pins in order.
- `selectable:` (boolean) - default false - Pins and rows are buttons that mark a place and dispatch select.
- PART `assistant-ui-elements-map-answer` - The card | states: data-selectable=true|false (pins and rows are buttons)
- PART `assistant-ui-elements-map-answer-map` - The map box
- PART `assistant-ui-elements-map-answer-grid-line` - A grid line
- PART `assistant-ui-elements-map-answer-route` - The dashed route
- PART `assistant-ui-elements-map-answer-pin` - A pin | states: data-active=true|false (the pin is the marked place)
- PART `assistant-ui-elements-map-answer-pin-dot` - A pin's dot
- PART `assistant-ui-elements-map-answer-list` - The list of places
- PART `assistant-ui-elements-map-answer-row` - A place | states: data-active=true|false (the row is the marked place)
- PART `assistant-ui-elements-map-answer-label` - A place's name
- PART `assistant-ui-elements-map-answer-detail` - A place's detail
- WIRING root: `community--assistant-ui-elements-map-answer` registers (if selectable); values active_id (if selectable); actions morphed on turbo:morph-element (if selectable)
