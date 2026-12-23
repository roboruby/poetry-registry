# community_kibo_ui_code_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_code_block (`kibo_ui_code_block`)

Class: Community::KiboUiCodeBlock::Component - BEM block `community-kibo_ui_code_block`.
- `data:` (any) - required - The files: an array of { language:, filename:, code: } hashes (icon: a Poetry icon name in place of the logo).
- `header:` (boolean) - default true - Renders the header: the file name, the language Select and Copy.
- `line_numbers:` (boolean) - default true - Numbers the lines.
- `syntax_highlighting:` (boolean) - default true - Colours the code; false renders it plain.
- `timeout:` (integer) - default 2000 - How long Copy shows its check after a copy, in milliseconds.
- `value:` (string) - The language of the file shown; the first file's when blank or unknown.
- PART `kibo-ui-code-block` - The frame round the header and the code | states: data-copied (from a copy until timeout: has passed: Copy shows a check)
- PART `kibo-ui-code-block-header` - The row holding the file name, the language Select and Copy
- PART `kibo-ui-code-block-files` - The header's file name row
- PART `kibo-ui-code-block-filename` - A file's name and logo; only the shown file's is visible
- PART `kibo-ui-code-block-copy` - Copy, a ghost icon button that copies the shown file's code
- PART `kibo-ui-code-block-body` - The files' code blocks
- PART `kibo-ui-code-block-item` - One file's code (Poetry's CodeBlock); only the shown file's is visible
- WIRING root: `community--kibo-ui-code-block` registers; values value, timeout, copied; actions change on poetry:select:change
- WIRING filename: `community--kibo-ui-code-block` targets filename
- WIRING item: `community--kibo-ui-code-block` targets item
- WIRING copy: `community--kibo-ui-code-block` actions copy on click
- RULE: data: is an array of { language:, filename:, code: } hashes; language: is the file's key and must be unique.
- RULE: value: is the language of the file shown first (the first file's when blank); header: false drops the header, the Select and Copy.
- RULE: Notation comments in code: ([!code highlight], [!code ++], [!code --]) tint their lines and are stripped from the shown and copied text.
