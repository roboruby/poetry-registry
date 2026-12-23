# community_astryx_component_timestamp - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_timestamp (`astryx_component_timestamp`)

Class: Community::AstryxComponentTimestamp::Component - BEM block `community-astryx_component_timestamp`.
- `auto_threshold:` (integer) - default 604800 - Seconds within which auto writes relative words; beyond them, the date and time.
- `color:` (symbol) - one of primary|secondary|disabled|placeholder|accent|inherit, default "secondary" - The colour role: primary, secondary, disabled, placeholder, accent or inherit.
- `href:` (string) - Makes the timestamp a link to this address; the link is the tab stop and the card's trigger.
- `live:` (boolean) - default false - Rewrites relative words as the clock moves.
- `now:` (any) - The instant relative and auto measure from; the time of the render when blank.
- `rel:` (string) - The link's rel.
- `size:` (symbol) - one of 4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl - A size of the Text scale over the type's.
- `target:` (string) - The link's target; _blank adds noopener noreferrer to rel.
- `time_format:` (symbol) - one of relative|relative_short|auto|date|date_long|date_weekday|date_time|time|system_date|system_date_time|system_time|unix_seconds, default "auto" - The words: relative, relative_short, auto, date, date_long, date_weekday, date_time, time, system_date, system_date_time, system_time or unix_seconds.
- `timezone_id:` (string) - The IANA zone the absolute formats are written in ("UTC", "America/Los_Angeles"); the app's zone when blank or "local".
- `timezone_shown:` (boolean) - default false - Writes the zone's abbreviation after date_time and time.
- `tooltip:` (boolean) - default true - Opens the hover card with the full time on hover and on keyboard focus (relative words, or any format with tooltip_entries).
- `tooltip_entries:` (any) - default [] - The card's rows: hashes of label:, timezone_id:, time_format: (full by default) and copyable:.
- `type:` (symbol) - one of body|large|label|supporting|code|display_1|display_2|display_3|inherit, default "supporting" - The Text type: body, large, label, supporting, code, display_1-3 or inherit.
- `value:` (any) - required - The instant: a Time, a Date, Unix seconds (milliseconds from 1e12) or an ISO 8601 string.
- `weight:` (symbol) - one of normal|medium|semibold|bold - A weight over the type's: normal, medium, semibold, bold.
- PART `astryx-component-timestamp` - The Text item's span round the <time> (or the link round it); with a card it sits in Poetry's hover card, a display: contents div | states: data-format=relative|relative_short|date|date_long|date_weekday|date_time|time|system_date|system_date_time|system_time|unix_seconds (always - the format the text is written in); data-type (always - the Text type); data-color (always - the colour role)
- PART `astryx-component-timestamp-card` - The card's body inside the hover card's panel: the rows and a status line
- PART `astryx-component-timestamp-rows` - The card's <dl> grid: an optional label column, the values, and a copy column | states: data-columns=label-value-action|label-value|value-action|value (always)
- PART `astryx-component-timestamp-status` - The card's visually hidden status line, which says a copy happened (a copy button is Poetry's button with data-astryx-component-timestamp-copy, and data-copied true or false for 1.5s after a copy)
- WIRING live: `community--astryx-component-timestamp` registers; values instant, relative, threshold, fallback, label
- WIRING time: `community--astryx-component-timestamp` targets time
- WIRING card: `community--astryx-component-timestamp` registers; values copied, failed
- WIRING copy: `community--astryx-component-timestamp` actions copy on click; targets copy
- WIRING status: `community--astryx-component-timestamp` targets status
- RULE: time_format: (never format:) picks the words: auto (the default) shows "2 hours ago" inside a week and the date and time beyond it.
- RULE: Pass timezone_id: for an absolute time that must read the same for everyone (a log, an incident); else it is the app's zone.
- RULE: tooltip_entries: [{ label:, timezone_id:, time_format:, copyable: }] gives the hover card its rows, and gives an absolute format a card.
- RULE: With a hover card the root sits in Poetry's hover card, whose root is a div: put it in a div or a span, never inside a <p>.
