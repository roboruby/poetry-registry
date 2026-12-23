# community_reui_code_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_code_block (`reui_code_block`)

Class: Community::ReuiCodeBlock::Component - BEM block `community-reui_code_block`.
- `variant:` (symbol) - one of default|ghost, default "default", required - default is the bordered card; ghost has no border and no fill, for a block inside something that frames it.
- `code:` (string) - The source to show. Unknown languages and highlight: false show it plain.
- `complete_announcement:` (string) - Read to a screen reader when a stream ends; "Code generation complete, N lines." when blank.
- `diff:` (any) - { added:, removed: } line specs.
- `focused_lines:` (any) - Lines kept sharp; the others dim until the block is hovered.
- `fold_regions:` (any) - Regions in place of indentation's: [{ start:, end: }] or ranges, source numbered.
- `foldable:` (boolean) - default false - A toggle in the gutter folds each region found by indentation.
- `folded:` (any) - The regions folded at first, by their start line.
- `highlight:` (boolean) - default true - false shows the code plain.
- `highlighted_lines:` (any) - Source lines to mark, [2, 3] or "2-4,7".
- `highlighted_words:` (any) - Words to mark: strings, or { word:, lines: } to mark a word on some lines only.
- `label:` (string) - The code region's accessible name; "<language> code" or "Code" when blank.
- `language:` (string) - The grammar (typescript, tsx, ruby, python, ... and the original's aliases).
- `line_levels:` (any) - { error:, warning:, info: } line specs.
- `lines:` (any) - Lines made elsewhere (parse_unified_diff, ansi_to_lines, or hashes of text:, number:, gutter: and state), shown as given in place of code:.
- `notation:` (boolean) - default false - Reads [!code highlight], [!code ++], [!code --], [!code focus], [!code error], [!code warning] and [!code word:X] comments into line state and takes them out of the code.
- `selectable:` (boolean) - default false - The lines are a listbox: click, Shift-click and the arrows select them.
- `selected_lines:` (any) - Source lines selected at first.
- `show_line_numbers:` (boolean) - default false - Numbers the lines in a sticky gutter.
- `start_line:` (integer) - default 1 - The first line's number; line specs stay source numbered.
- `streaming:` (boolean) - default false - The code is still arriving: a caret after the last line, the region busy.
- `wrap:` (boolean) - default false - Wraps long lines instead of scrolling sideways.
- PART `reui-code-block` - The block: a card (or nothing, ghost) round its header and code (group/reui-code-block) | states: data-variant=default|ghost (always - variant:); data-has-header (a header is written); data-has-diff (a line is added or removed); data-foldable (foldable:); data-gutter-channel (foldable: (the gutter keeps room for the toggles)); data-streaming (streaming:, or while a replay runs)
- PART `reui-code-block-header` - block.header: the row over the code
- PART `reui-code-block-title` - block.title: the file name, mono and muted
- PART `reui-code-block-language` - block.language: the language in a small chip | states: data-unsupported (the language is not one the block knows)
- PART `reui-code-block-copy` - block.copy_button: Poetry's Button, copying the code | states: data-position=pinned|inline (always); data-copied (for timeout: after a copy); data-copy-failed (for two seconds after a refused write)
- PART `reui-code-block-download` - block.download_button: Poetry's Button as a link that saves the code | states: data-position=pinned|inline (always)
- PART `reui-code-block-content` - The code surface, where code_content is written or after the parts
- PART `reui-code-block-status` - A polite status that says when a stream ends
- PART `reui-code-block-viewport` - The scroll region (role=region, named, a tab stop unless the lines are selectable)
- PART `reui-code-block-pre` - The pre holding the lines; a listbox when selectable | states: data-code-line-numbers (show_line_numbers:); data-wrap (wrap:); data-selectable (selectable:)
- PART `reui-code-block-code` - The code element; the syntax palette reads here
- PART `reui-code-block-line` - One line; its number is drawn from data-code-line or data-gutter | states: data-code-line (always - the displayed number); data-gutter (a gutter label); data-highlighted (marked); data-diff=add|remove (added or removed); data-level=error|warning|info (a diagnostic); data-focused (kept sharp); data-blurred (dimmed by focus); data-selected (selected); data-active (under the pointer or the keyboard); data-folded (its region is folded); data-unstreamed (not yet replayed)
- PART `reui-code-block-line-content` - The line's text, its fold marker and the caret
- PART `reui-code-block-line-text` - The line's highlighted text, what Copy reads
- PART `reui-code-block-word` - A marked word
- PART `reui-code-block-fold-toggle` - The gutter toggle of a fold region | states: data-state=folded|unfolded (always)
- PART `reui-code-block-fold-marker` - "... N lines" after a folded line; unfolds it
- PART `reui-code-block-caret` - The underline caret after the last line while streaming
- PART `reui-code-block-line-actions` - line_actions: the line's own actions, shown while it is active | states: data-side=end|gutter (always)
- WIRING root: `community--reui-code-block` registers; values selected, folded, complete; actions command on command
- WIRING viewport: `community--reui-code-block` targets viewport
- WIRING pre: `community--reui-code-block` actions hover on pointerover, leave on pointerleave, enter on focusin, press on mousedown, pick on click, navigate on keydown; targets pre
- WIRING status: `community--reui-code-block` targets status
- WIRING caret: `community--reui-code-block` targets caret
- WIRING copy: `community--reui-code-block` actions copy on click
- WIRING download: `community--reui-code-block` actions download on click
- RULE: reui_code_block(code:, language:) is a whole block; the block yields parts: block.header with block.title, block.language and block.copy_button inside it; a copy_button outside a header is pinned over the code.
- RULE: Mark lines with highlighted_lines:, diff: { added:, removed: }, line_levels: { error:, warning:, info: } and focused_lines: (specs like [2, 3] or "2-4,7", source numbered); highlighted_words: marks words.
- RULE: A patch is Component.parse_unified_diff(patch): one file per entry, its lines: into a block; a chat reply is Component.markdown_fences(text): prose and code parts.
- RULE: block.line_actions { |line| ... } draws on the line under the pointer or keyboard; line.number, line.text and line.state (highlighted, diff, level, focused) say which. Return nil for no actions.
- RULE: Give the block an id: and drive it from buttons with command: ("--fold-all", "--unfold-all", "--replay", "--reference", "--replace") and commandfor: that id.
