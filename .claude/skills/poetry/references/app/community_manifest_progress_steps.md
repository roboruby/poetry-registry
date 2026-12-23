# community_manifest_progress_steps - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_progress_steps (`manifest_progress_steps`)

Class: Community::ManifestProgressSteps::Component - BEM block `community-manifest_progress_steps`.
- `steps:` (any) - The steps as a list of { label:, status: } hashes.
- PART `manifest-progress-steps` - The card holding the steps
- PART `manifest-progress-steps-step` - One step, data-status completed, current or pending
- RULE: steps: is a list of { label:, status: } hashes; status is completed, current or pending (default). With no steps: the checkout trail shows.
- RULE: Display only: there is no behaviour, the host decides each step's status.
