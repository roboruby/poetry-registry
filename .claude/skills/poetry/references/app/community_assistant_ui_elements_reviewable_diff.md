# community_assistant_ui_elements_reviewable_diff - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_reviewable_diff (`assistant_ui_elements_reviewable_diff`)

Class: Community::AssistantUiElementsReviewableDiff::Component - BEM block `community-assistant_ui_elements_reviewable_diff`.
- `apply_url:` (string) - default nil - POST target for Apply; absent drops the button.
- `discard_url:` (string) - default nil - POST target for Discard (sends hunk_id); absent drops the button.
- `filename:` (string) - required - The file the diff changes.
- `hunks:` (any) - default [] - Hunks {id:, range:, decision:, lines:}.
- `id:` (string) - default nil - The root's DOM id; hunks take <id>_hunk_<hunk id>.
- `keep_url:` (string) - default nil - POST target for Keep (sends hunk_id); absent drops the button.
- PART `assistant-ui-elements-reviewable-diff` - The diff card
- PART `assistant-ui-elements-reviewable-diff-header` - Filename and kept count
- PART `assistant-ui-elements-reviewable-diff-filename` - The filename
- PART `assistant-ui-elements-reviewable-diff-kept` - The kept count
- PART `assistant-ui-elements-reviewable-diff-hunk` - One hunk (data-hunk-id, data-decision)
- PART `assistant-ui-elements-reviewable-diff-range` - A hunk's range header
- PART `assistant-ui-elements-reviewable-diff-actions` - A hunk's buttons or decision
- PART `assistant-ui-elements-reviewable-diff-discard` - The Discard button
- PART `assistant-ui-elements-reviewable-diff-keep` - The Keep button
- PART `assistant-ui-elements-reviewable-diff-decision` - The decision label
- PART `assistant-ui-elements-reviewable-diff-lines` - A hunk's line scroller
- PART `assistant-ui-elements-reviewable-diff-line` - One diff line (data-kind)
- PART `assistant-ui-elements-reviewable-diff-gutter` - A line's +/- gutter
- PART `assistant-ui-elements-reviewable-diff-footer` - Review status and Apply
- PART `assistant-ui-elements-reviewable-diff-left` - The left-to-review text
- PART `assistant-ui-elements-reviewable-diff-apply` - The Apply button
- WIRING root: `community--assistant-ui-elements-reviewable-diff` registers; actions decide on submit, settled on turbo:submit-end, morphed on turbo:morph-element
- RULE: hunks: is [{id:, range:, decision: "pending" | "kept" | "discarded", lines: [{kind: "context" | "added" | "removed", text:}]}].
- RULE: keep_url:, discard_url:, apply_url: are POST targets; keep and discard send hunk_id. A missing url drops its button.
- RULE: id: names the root; each hunk's DOM id is <id>_hunk_<hunk id>.
