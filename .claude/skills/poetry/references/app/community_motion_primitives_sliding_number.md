# community_motion_primitives_sliding_number - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_sliding_number (`motion_primitives_sliding_number`)

Class: Community::MotionPrimitivesSlidingNumber::Component - BEM block `community-motion_primitives_sliding_number`.
- `decimal_separator:` (string) - default "." - The character between the whole and decimal digits.
- `pad_start:` (boolean) - default false - Pads a whole part under 10 with a leading zero (07).
- `value:` (float) - required - The number.
- PART `motion-primitives-sliding-number` - The number; the digits slide in the aria-hidden display
- PART `motion-primitives-sliding-number-reader` - The number for screen readers, visually hidden
- PART `motion-primitives-sliding-number-display` - The visible sign, digits and separator
- PART `motion-primitives-sliding-number-minus` - The minus sign | states: hidden (not negative)
- PART `motion-primitives-sliding-number-integer` - The whole digits, ones place first in the markup, shown left to right
- PART `motion-primitives-sliding-number-separator` - The decimal separator | states: hidden (no decimals)
- PART `motion-primitives-sliding-number-decimals` - The decimal digits
- PART `motion-primitives-sliding-number-digit` - One place: a 1ch window on --community-motion-primitives-sliding-number-digit
- PART `motion-primitives-sliding-number-sizer` - An invisible 0 that gives the window its height
- PART `motion-primitives-sliding-number-numeral` - One figure of the column, offset from the window by the digit
- WIRING root: `community--motion-primitives-sliding-number` registers; values value, pad_start
- WIRING reader: `community--motion-primitives-sliding-number` targets reader
- WIRING minus: `community--motion-primitives-sliding-number` targets minus
- WIRING integer: `community--motion-primitives-sliding-number` targets integer
- WIRING separator: `community--motion-primitives-sliding-number` targets separator
- WIRING decimals: `community--motion-primitives-sliding-number` targets decimals
- RULE: value: is the real number, rendered by the server. Change it with a Turbo morph (turbo_stream.replace with method: :morph, or a morphing refresh) or by setting the value attribute, and each digit slides there.
- RULE: The digits take the surrounding font: size and weight them on a wrapper (font-mono reads best).
