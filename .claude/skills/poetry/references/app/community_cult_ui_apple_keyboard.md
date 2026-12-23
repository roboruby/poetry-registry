# community_cult_ui_apple_keyboard - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_apple_keyboard (`cult_ui_apple_keyboard`)

Class: Community::CultUiAppleKeyboard::Component - BEM block `community-cult_ui_apple_keyboard`.
- PART `cult-ui-apple-keyboard` - The scroll region that holds the keyboard
- PART `cult-ui-apple-keyboard-case` - The aluminium case, the picture of the keyboard
- PART `cult-ui-apple-keyboard-row` - A row of keys
- PART `cult-ui-apple-keyboard-key` - A key, which shows its pressed look while the pointer is down
- PART `cult-ui-apple-keyboard-touch-id` - The Touch ID key at the end of the function row
- PART `cult-ui-apple-keyboard-space` - The space bar
- RULE: The keyboard takes no options and no content: every key is the original's. It is a picture, so its keys are not controls.
- RULE: It is wider than a narrow container, so it scrolls sideways inside its own region.
