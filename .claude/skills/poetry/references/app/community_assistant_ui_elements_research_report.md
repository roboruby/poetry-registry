# community_assistant_ui_elements_research_report - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_research_report (`assistant_ui_elements_research_report`)

Class: Community::AssistantUiElementsResearchReport::Component - BEM block `community-assistant_ui_elements_research_report`.
- `id:` (string) - default nil - DOM id of the root.
- `sections:` (any) - default [] - Sections {id:, heading:, state:, sources:, preview:}.
- `sources_read:` (integer) - default 0 - Sources read so far.
- `title:` (string) - default "" - The report title.
- PART `assistant-ui-elements-research-report` - The report root
- PART `assistant-ui-elements-research-report-header` - Title and summary
- PART `assistant-ui-elements-research-report-title` - The title
- PART `assistant-ui-elements-research-report-summary` - The done/total summary
- PART `assistant-ui-elements-research-report-sections` - The section list
- PART `assistant-ui-elements-research-report-section` - One section
- PART `assistant-ui-elements-research-report-marker` - A section's state marker
- PART `assistant-ui-elements-research-report-heading` - A section's heading
- PART `assistant-ui-elements-research-report-sources` - A section's source count
- PART `assistant-ui-elements-research-report-preview` - A section's preview
- RULE: sections: are hashes {id:, heading:, state: pending|writing|done, sources:, preview:}.
- RULE: With id:, each section's DOM id is <id>_section_<section id>; the host replaces it to stream a state change.
