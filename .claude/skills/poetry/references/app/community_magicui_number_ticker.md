# community_magicui_number_ticker - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_number_ticker (`magicui_number_ticker`)

Class: Community::MagicuiNumberTicker::Component - BEM block `community-magicui_number_ticker`.
- `animate:` (boolean) - default true - Turns the count off; the number renders the same.
- `decimal_places:` (integer) - default 0 - Fraction digits the number always shows.
- `delay:` (float) - default 0 - Seconds to wait once in view before the count starts.
- `direction:` (symbol) - one of up|down, default "up" - up counts start_value to value; down counts value to start_value.
- `locale:` (string) - The locale the number is formatted for; the request's when blank.
- `start_value:` (float) - default 0 - The other end of the count: where it starts going up, where it lands going down.
- `value:` (float) - required - The target number (the start of the count when direction is down).
- PART `magicui-number-ticker` - The number, counted by poetry-motion's ticker
- RULE: value: is the real number; the server renders it and the count only decorates it.
- RULE: direction: :down counts from value: to start_value:, and start_value: is then the number that stays.
