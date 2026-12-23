# community_cult_ui_code_block - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_code_block (`cult_ui_code_block`)

Class: Community::CultUiCodeBlock::Component - BEM block `community-cult_ui_code_block`.
- `code:` (string) - The code of a single block, when tabs: is not given.
- `label:` (string) - The tab list's accessible name, or the single block's code region's.
- `language:` (string) - default "bash" - The single block's language (the lexer rouge highlights it with).
- `tabs:` (any) - The blocks, each a hash of label:, code: and language: (bash when blank); two or more draw the tab bar.
- PART `cult-ui-code-block` - The frame: a rounded border round the tab bar and the code | states: data-copied (for two seconds after a copy: the button reads Copied and shows a check); data-direction=forward|backward (from a tab change until the code has slid in)
- PART `cult-ui-code-block-copy` - The Copy button floating in a block's top right corner
- PART `cult-ui-code-block-copy-text` - The button's Copy, shown at rest
- PART `cult-ui-code-block-copied-text` - The button's Copied, shown after a copy
- WIRING root: `community--cult-ui-code-block` registers; actions change on poetry:tabs:change, copied on poetry:clipboard-text:copied, settle on animationend, morphed on turbo:morph-element
- RULE: tabs: takes hashes of label:, code: and language:; two or more draw the tab bar, one draws a plain block.
- RULE: code: and language: draw a single block with no tab bar; tabs: wins when both are given.
- RULE: label: names the tab list (or the single block's code region) for assistive technology.
