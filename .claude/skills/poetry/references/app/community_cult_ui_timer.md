# community_cult_ui_timer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_timer (`cult_ui_timer`)

Class: Community::CultUiTimer::Component - BEM block `community-cult_ui_timer`.
- `size:` (symbol) - one of sm|md|lg, default "md", required - The height, padding and text size: sm, md or lg.
- `variant:` (symbol) - one of default|outline|ghost|destructive, default "default", required - The surface: default, outline, ghost or destructive.
- `format:` (any) - default "ss_ms" - How the elapsed time reads: ss_ms (00.00), mm_ss (00:00) or hh_mm_ss (00:00:00).
- `label:` (string) - The timer's accessible name; defaults to a translated "Timer".
- `loading:` (boolean) - default false - Runs the timer from load and spins the icon; with motion reduced it holds still.
- `time:` (string) - A fixed text to show; the timer then does not count.
- PART `cult-ui-timer` - The timer pill (role timer, live announcements off)
- PART `cult-ui-timer-icon` - The clock, spinning while the timer is loading or running
- PART `cult-ui-timer-display` - The time, in a tabular monospace face
- WIRING root (if): `community--cult-ui-timer` registers; values format, loading; actions command on command
- WIRING display (if): `community--cult-ui-timer` targets display
- RULE: Without time: it counts from zero; give it an id: and move it with buttons: poetry_button(command: "--start" (or "--stop", "--reset", "--toggle"), commandfor: the timer's id). Start counts from zero again; reset sets zero.
- RULE: time: shows that text and never counts; loading: true then only spins the icon.
- RULE: The timer is announced as a timer and its changes are not read out; name it with label:.
