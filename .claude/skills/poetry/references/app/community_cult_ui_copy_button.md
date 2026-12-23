# community_cult_ui_copy_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_copy_button (`cult_ui_copy_button`)

Class: Community::CultUiCopyButton::Component - BEM block `community-cult_ui_copy_button`.
- `layout:` (symbol) - one of inline|overlay, default "inline" - inline sits in the flow beside text; overlay pins to the top right of a positioned parent.
- `size:` (symbol) - one of icon|icon-xs|icon-sm|icon-lg, default "icon" - The Button icon size: icon, icon-xs, icon-sm or icon-lg.
- `value:` (string) - required - The text the button copies.
- `variant:` (symbol) - one of default|destructive|outline|secondary|ghost|link, default "ghost" - The Button variant: ghost, outline, secondary, default, destructive or link.
- PART `cult-ui-copy-button` - The Button itself - the controller rides here | states: data-copied=true|false (always - true for two seconds after a copy)
- PART `cult-ui-copy-button-status` - The polite live region that says Copied
- PART `cult-ui-copy-button-icons` - The 16px box the copy and check glyphs stack in
- PART `cult-ui-copy-button-copy` - The copy glyph, shown at rest
- PART `cult-ui-copy-button-check` - The check glyph, shown after a copy
- WIRING root: `community--cult-ui-copy-button` registers; values text, label, copied_label, message; actions copy on click
- WIRING status: `community--cult-ui-copy-button` targets status
- RULE: value: is the exact text that lands on the clipboard.
- RULE: layout: :overlay needs a positioned parent (relative) and sits in its top right corner; :inline sits beside text.
