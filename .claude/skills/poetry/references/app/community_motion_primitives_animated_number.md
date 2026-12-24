# community_motion_primitives_animated_number - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_animated_number (`motion_primitives_animated_number`)

Class: Community::MotionPrimitivesAnimatedNumber::Component - BEM block `community-motion_primitives_animated_number`.
- `as:` (symbol) - one of span|div|p|h1|h2|h3|h4|h5|h6|strong|b, default "span" - The element the number renders in.
- `from:` (float) - Where the count starts on load; blank shows the number without a count.
- `locale:` (string) - The locale the number is formatted for; the request's when blank.
- `spring:` (any) - default {"stiffness" => 100, "damping" => 10} - The count's spring: { stiffness:, damping:, mass: } (mass 1 when left out) or a poetry-motion spring token; the original's 100, 10 and 1 by default.
- `value:` (float) - required - The number shown, rounded to a whole number.
- PART `motion-primitives-animated-number` - The number, sprung by poetry-motion's ticker: from from: on load, and to each new value
- RULE: value: is the real number, rendered by the server; from: only decorates it with a count.
- RULE: Without from: the number renders still, as the original does on mount, and springs when it changes: render it again with a Turbo morph.
