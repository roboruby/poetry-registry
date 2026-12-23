# community_assistant_ui_diff_viewer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_diff_viewer (`assistant_ui_diff_viewer`)

Class: Community::AssistantUiDiffViewer::Component - BEM block `community-assistant_ui_diff_viewer`.
- `size:` (symbol) - one of sm|default|lg, default "default" - The type: sm 11px, default 12.5px, lg 13.5px.
- `variant:` (symbol) - one of default|ghost|muted, default "default" - The panel: default (a border and faint fill), ghost (none) or muted (a stronger fill).
- `copyable:` (boolean) - default true - The header's copy button, which copies the file's unified diff.
- `max_collapsed_lines:` (integer) - A file with more rendered rows than this opens clipped under a Show all toggle.
- `new_name:` (string) - The new file's name, with new_text:.
- `new_text:` (string) - The text after the change.
- `old_name:` (string) - The old file's name, with old_text:.
- `old_text:` (string) - The text before the change, compared with new_text: when there is no patch:.
- `patch:` (string) - A unified diff, as git diff prints it; several files render one after another.
- `show_icon:` (boolean) - default false - The file-extension badge before the name.
- `show_line_numbers:` (boolean) - default true - The line-number gutter.
- `show_stats:` (boolean) - default true - The +added and -removed counts in the header.
- `view_mode:` (symbol) - one of unified|split, default "unified" - unified (one column) or split (old left, new right).
- PART `assistant-ui-diff-viewer` - The root | states: data-view-mode=unified|split (always)
- PART `assistant-ui-diff-viewer-file` - One file of the patch | states: data-collapsed (while a long file is clipped)
- PART `assistant-ui-diff-viewer-header` - The file name, badge, stats and copy button | states: data-copied (for a beat after a copy)
- PART `assistant-ui-diff-viewer-file-badge` - The file extension
- PART `assistant-ui-diff-viewer-stats` - The added and removed counts
- PART `assistant-ui-diff-viewer-copy` - The copy button
- PART `assistant-ui-diff-viewer-content` - The scrolling lines
- PART `assistant-ui-diff-viewer-line` - One unified row | states: data-type=add|del|normal|marker (always)
- PART `assistant-ui-diff-viewer-line-number` - A line number
- PART `assistant-ui-diff-viewer-indicator` - The + / - gutter
- PART `assistant-ui-diff-viewer-line-content` - A line's text
- PART `assistant-ui-diff-viewer-split-line` - One split row
- PART `assistant-ui-diff-viewer-split-left` - The old side of a split row | states: data-type=del|normal|empty (always)
- PART `assistant-ui-diff-viewer-split-right` - The new side of a split row | states: data-type=add|normal|marker|empty (always)
- PART `assistant-ui-diff-viewer-toggle` - Show all N lines / Show less
- RULE: Pass patch: (a unified diff, several files allowed) or old_text: and new_text:, never both; patch: wins.
- RULE: A file header (name, stats, copy) shows only when the file has a name: from the patch's ---/+++ lines, or old_name:/new_name: with texts.
- RULE: max_collapsed_lines: clips each file longer than that many rendered rows under a Show all toggle.
