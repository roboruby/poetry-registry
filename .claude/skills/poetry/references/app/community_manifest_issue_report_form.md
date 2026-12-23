# community_manifest_issue_report_form - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_issue_report_form (`manifest_issue_report_form`)

Class: Community::ManifestIssueReportForm::Component - BEM block `community-manifest_issue_report_form`.
- `attempted_actions:` (any) - default [] - Troubleshooting steps a reporter can mark as tried.
- `categories:` (any) - default {} - A hash of category name to its subcategory names.
- `frequencies:` (any) - default [] - The Frequency choices, { value:, label: } hashes.
- `impacts:` (any) - default [] - The Impact choices, { value:, label: } hashes.
- `locations:` (any) - default [] - The Location choices, a list of strings.
- `show_title:` (boolean) - default true - Whether the title shows.
- `teams:` (any) - default [] - The Team choices, a list of strings.
- `title:` (string) - The heading over the form.
- `urgencies:` (any) - default [] - The Urgency choices, { value:, label: } hashes.
- `url:` (string) - Where the form posts (defaults to the current page).
- PART `manifest-issue-report-form` - The card holding the title and the form
- PART `manifest-issue-report-form-subcategory` - One category's subcategory select (the first stands in until a category is picked)
- PART `manifest-issue-report-form-action` - One attempted-action chip: a checkbox worn as a pill
- PART `manifest-issue-report-form-actions` - The row of Attach a file and Submit, the attached files above it
- WIRING root: `community--manifest-issue-report-form` registers; actions change on poetry:select:change/turbo:morph-element
- RULE: categories: is a hash of category name to its list of subcategory names.
- RULE: impacts:, urgencies: and frequencies: are lists of { value:, label: } hashes (a plain string is both).
- RULE: The form posts to url: as params[:issue_report]; attempted_actions and attachments arrive as arrays.
