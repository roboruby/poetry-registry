# community_assistant_ui_elements_job_progress - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_job_progress (`assistant_ui_elements_job_progress`)

Class: Community::AssistantUiElementsJobProgress::Component - BEM block `community-assistant_ui_elements_job_progress`.
- `cancel_url:` (string) - The route the cancel button posts to; absent hides the button.
- `elapsed_ms:` (any) - How long the job took, shown once it has ended.
- `eta:` (string) - default "" - Time left, shown while the job runs.
- `outcome:` (any) - { status:, summary: } once the job has ended.
- `stage_index:` (any) - default 0 - How many stages are finished.
- `stage_progress:` (any) - default 0 - 0 to 1 within the current stage.
- `stages:` (any) - default [] - List of { name:, weight:, description: }.
- `title:` (string) - required - The job's name.
- PART `assistant-ui-elements-job-progress` - The card root | states: data-state=running|done|success|partial|failed|cancelled (the job's state)
- PART `assistant-ui-elements-job-progress-icon` - The state icon
- PART `assistant-ui-elements-job-progress-title` - The job title
- PART `assistant-ui-elements-job-progress-meta` - The eta, elapsed time or status word
- PART `assistant-ui-elements-job-progress-cancel` - The cancel button
- PART `assistant-ui-elements-job-progress-bar` - The progress track
- PART `assistant-ui-elements-job-progress-fill` - The progress fill
- PART `assistant-ui-elements-job-progress-stages` - The stage names
- PART `assistant-ui-elements-job-progress-stage` - One stage name; data-current marks the current one
- PART `assistant-ui-elements-job-progress-description` - The current stage's description
- PART `assistant-ui-elements-job-progress-summary` - The outcome summary
- PART `assistant-ui-elements-job-progress-announcement` - The screen reader status
- WIRING root: `community--assistant-ui-elements-job-progress` registers
