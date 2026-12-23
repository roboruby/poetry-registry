# community_assistant_ui_elements_code_diff - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_code_diff (`assistant_ui_elements_code_diff`)

Class: Community::AssistantUiElementsCodeDiff::Component - BEM block `community-assistant_ui_elements_code_diff`.
- `additions:` (integer) - default 0 - The added-lines count.
- `cycle:` (integer) - default 0 - Part of each row's key: a new value plays every row's entrance again.
- `deletions:` (integer) - default 0 - The removed-lines count.
- `filename:` (string) - The file name in the header.
- `lines:` (any) - default [] - Rows as {kind:, text:}.
- PART `assistant-ui-elements-code-diff` - The card
- PART `assistant-ui-elements-code-diff-header` - File name and counts
- PART `assistant-ui-elements-code-diff-filename` - The file name
- PART `assistant-ui-elements-code-diff-counts` - The +/- counts
- PART `assistant-ui-elements-code-diff-scroll` - The sideways scroller
- PART `assistant-ui-elements-code-diff-surface` - The block wrapping all rows
- PART `assistant-ui-elements-code-diff-row` - One diff line; its id is the card's id, the cycle, its index and its text's checksum | states: data-kind=context|added|removed (the line's kind)
- PART `assistant-ui-elements-code-diff-gutter` - The +/minus mark
- PART `assistant-ui-elements-code-diff-text` - The line's text
- RULE: lines: is a list of {kind: 'context' | 'added' | 'removed', text:}; additions: and deletions: are the counts shown in the header.
- RULE: cycle: (an integer) plays the rows' entrance again when it changes; give the card a stable id: when a Turbo Stream renders it.
