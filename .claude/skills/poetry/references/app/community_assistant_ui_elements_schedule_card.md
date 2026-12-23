# community_assistant_ui_elements_schedule_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_schedule_card (`assistant_ui_elements_schedule_card`)

Class: Community::AssistantUiElementsScheduleCard::Component - BEM block `community-assistant_ui_elements_schedule_card`.
- `cadence:` (string) - required - How often it runs, in words (every weekday · 9:00).
- `enabled:` (boolean) - default false - true when the schedule is running; false shows paused.
- `history:` (any) - default [] - Recent runs [{id:, at:, ok:}].
- `name:` (string) - required - The task's name.
- `next_run:` (string) - required - When it runs next; shown while enabled.
- `toggle_url:` (string) - Where the switch posts enabled=true|false; without it the switch is inert.
- PART `assistant-ui-elements-schedule-card` - The card | states: data-enabled=true|false (always)
- PART `assistant-ui-elements-schedule-card-icon` - The clock tile
- PART `assistant-ui-elements-schedule-card-name` - The task's name
- PART `assistant-ui-elements-schedule-card-cadence` - The cadence
- PART `assistant-ui-elements-schedule-card-switch` - The pause and resume switch (role switch)
- PART `assistant-ui-elements-schedule-card-thumb` - The switch's thumb
- PART `assistant-ui-elements-schedule-card-next` - The next-run row
- PART `assistant-ui-elements-schedule-card-next-value` - The next run, shown while enabled
- PART `assistant-ui-elements-schedule-card-paused` - The word paused, shown while paused
- PART `assistant-ui-elements-schedule-card-history` - The recent runs
- PART `assistant-ui-elements-schedule-card-run` - One run | states: data-ok=true|false (always)
- PART `assistant-ui-elements-schedule-card-run-at` - A run's time
- PART `assistant-ui-elements-schedule-card-run-status` - A run's ok or failed label
- WIRING root: `community--assistant-ui-elements-schedule-card` registers; actions toggled on submit, settled on turbo:submit-end, morphed on turbo:morph-element
- RULE: history: is [{id:, at:, ok:}], newest first (id: is the host's, not rendered); ok: true draws a check, false a cross.
- RULE: toggle_url: absent renders the switch as an inert button; present, it posts enabled=true|false and the server replies with the card re-rendered (same id:).
