# community_assistant_ui_number_roll - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_number_roll (`assistant_ui_number_roll`)

Class: Community::AssistantUiNumberRoll::Component - BEM block `community-assistant_ui_number_roll`.
- `duration:` (integer) - default 500 - The roll's length in milliseconds; entering and leaving characters take 60% of it.
- `format:` (any) - default {} - Intl.NumberFormat options, camelCase keys (style, currency, minimumFractionDigits, maximumFractionDigits, minimumIntegerDigits, useGrouping, notation).
- `locale:` (string) - The Intl locale the browser formats with; the server writes English.
- `prefix:` (string) - Text before the number.
- `suffix:` (string) - Text after the number.
- `trend:` (symbol) - one of auto|up|down, default "auto" - Which way digits roll: auto (by the change's sign), up or down.
- `value:` (float) - required - The number shown.
- PART `assistant-ui-number-roll` - The number
- PART `assistant-ui-number-roll-text` - The formatted number for screen readers
- PART `assistant-ui-number-roll-plain` - The formatted number shown where CSS mod() is missing
- PART `assistant-ui-number-roll-rolls` - The aria-hidden parts, keyed so a change keeps each place
- PART `assistant-ui-number-roll-part` - One character, sliding in or out (data-entered, data-exiting)
- PART `assistant-ui-number-roll-digit` - A digit: ten cells positioned by --aui-number-roll-pos
- PART `assistant-ui-number-roll-symbol` - A sign, separator, currency or compact suffix
- WIRING root: `community--assistant-ui-number-roll` registers; values value, format (if), locale (if), prefix (if), suffix (if), trend (unless), duration; actions command on command
- WIRING text: `community--assistant-ui-number-roll` targets text
- WIRING plain: `community--assistant-ui-number-roll` targets plain
- WIRING rolls: `community--assistant-ui-number-roll` targets rolls
- RULE: value: is the real number; the server renders it formatted, and a change rolls to the new one.
- RULE: format: takes Intl.NumberFormat options with camelCase keys; pass locale: so server and browser agree.
