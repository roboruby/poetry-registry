# community_cult_ui_rolling_number - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_rolling_number (`cult_ui_rolling_number`)

Class: Community::CultUiRollingNumber::Component - BEM block `community-cult_ui_rolling_number`.
- `damping:` (float) - default 15 - The spring's damping: more settles with less overshoot.
- `format:` (any) - Intl.NumberFormat options, camelCase keys: style (decimal, currency, percent), currency, minimumFractionDigits, maximumFractionDigits.
- `locale:` (string) - The locale the number is formatted for; the request's when blank.
- `mass:` (float) - default 0.8 - The spring's mass: a heavier number rolls slower and swings further.
- `max:` (float) - The highest number a command button may take it to; one whose step would go higher is disabled.
- `min:` (float) - The lowest number a command button may take it to; one whose step would go lower is disabled.
- `precision:` (integer) - default 0 - The decimal places the number rounds to, rolling and at rest.
- `stiffness:` (float) - default 75 - The spring's stiffness: a stiffer number rolls faster.
- `value:` (float) - required - The number.
- PART `cult-ui-rolling-number` - The number; the roll runs in the aria-hidden display
- PART `cult-ui-rolling-number-reader` - The number for screen readers, visually hidden
- PART `cult-ui-rolling-number-display` - The visible digits, rolled by the controller and set to the server's text when they land
- WIRING root: `community--cult-ui-rolling-number` registers; values value, mass, stiffness, damping, precision, format (if), locale, min (if), max (if); actions command on command
- WIRING reader: `community--cult-ui-rolling-number` targets reader
- WIRING display: `community--cult-ui-rolling-number` targets display
- RULE: value: is the real number, rendered by the server. Change it with a Turbo morph (turbo_stream.replace with method: :morph, or a morphing refresh) and it rolls there; a plain replace starts a new number.
- RULE: format: takes Intl.NumberFormat options (style decimal, currency or percent; currency; minimumFractionDigits; maximumFractionDigits), and the server formats the same number the browser rolls to.
- RULE: Give the number an id: to tune it from the page: a range input or poetry_slider with data-cult-ui-rolling-number-for: the id and data-cult-ui-rolling-number-spring: mass, stiffness or damping sets that spring setting, and an <output> with the same two attributes shows it.
- RULE: min: and max: bound the number for command buttons: one whose step would pass a bound is disabled.
