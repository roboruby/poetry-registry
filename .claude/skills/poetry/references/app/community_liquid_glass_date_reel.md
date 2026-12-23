# community_liquid_glass_date_reel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_date_reel (`liquid_glass_date_reel`)

Class: Community::LiquidGlassDateReel::Component - BEM block `community-liquid_glass_date_reel`.
- `mode:` (symbol) - one of datetime|date|time, default "datetime", required - :datetime (the date and the time), :date or :time: which reels it has.
- `described_by:` (string) - Ids for aria-describedby (a hint or an error).
- `disabled:` (boolean) - default false - Faded, and neither the reels nor the keys move it.
- `hour_cycle:` (integer) - one of 12|24 - 12 or 24: the clock. Unset, the page's language decides (the server draws 12 hours).
- `input_id:` (string) - The native input's id: the target of a Field's label (id: is the picker's).
- `intro:` (boolean) - default true - The reels turn in one after another the first time the picker is seen.
- `invalid:` (boolean) - default false - Marks it invalid: the band's text turns red.
- `label:` (string) - The accessible name of the group of reels, when no Field labels it.
- `locale:` (string) - The order of the reels, the month names and AM/PM; the page's language when unset.
- `max:` (any) - The latest value: outside it the band's text turns red. Also where the year reel ends (20 years ahead when unset).
- `min:` (any) - The earliest value (ISO, a Date or a Time): outside it the band's text turns red. Also where the year reel begins (100 years back when unset).
- `minute_step:` (integer) - one of 1|5|10|15|30, default 1 - Minutes between two entries of the minute reel: 1, 5, 10, 15 or 30.
- `name:` (string) - required - The form field name; the ISO value posts under it, with or without JavaScript.
- `readonly:` (boolean) - default false - The value shows and takes focus, but cannot be changed.
- `required:` (boolean) - default false - Marks the native input required.
- `value:` (any) - The value, ISO for the mode ("2026-12-10T09:00", "2026-12-10" or "09:00") or a Date or Time; left out, the reels start at now, on the minute step.
- PART `liquid-glass-date-reel` - The picker: the reels side by side under one band | states: data-disabled (disabled: is set: faded, and nothing moves it); data-invalid (invalid: is set, or the value is outside min: and max:); data-dragging (a reel is held by the pointer); data-liquid-glass-date-reel-intro (waiting to turn in, with motion allowed)
- PART `liquid-glass-date-reel-band` - The flat band across the reels, behind the entry each one holds
- PART `liquid-glass-date-reel-reels` - The row of reels, on the same columns as Poetry's segments
- PART `liquid-glass-date-reel-reel` - One reel (data-type: month, day, year, hour, minute or dayPeriod)
- PART `liquid-glass-date-reel-sizer` - Every entry of a reel, out of sight: it makes the reel as wide as its widest entry
- PART `liquid-glass-date-reel-drum` - The reel's rows, faint, turned on the drum
- PART `liquid-glass-date-reel-lens` - The same rows, sharp, seen only through the band
- PART `liquid-glass-date-reel-row` - One row of a drum or a lens
- WIRING root: `community--liquid-glass-date-reel` registers; values mode, locale (if), minute_step, year_min, year_max, intro, invalid (if invalid); actions command on command
- WIRING reel: `community--liquid-glass-date-reel` targets reel
- RULE: The value is ISO, as the mode's native input takes it: 2026-12-10T09:00, 2026-12-10 (mode: :date) or 09:00 (mode: :time); params[name] carries it.
- RULE: Name it with label: or a Field's label (input_id: is the input's id); the reels are Poetry's segments.
- RULE: A button with commandfor: the picker's id, command: "--set" and value: an ISO string sets it from the page; the reels turn to it.
- RULE: It is not glass: the band is a flat fill, so it needs nothing behind it.
