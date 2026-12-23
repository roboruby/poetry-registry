# community_magicui_confetti - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_confetti (`magicui_confetti`)

Class: Community::MagicuiConfetti::Component - BEM block `community-magicui_confetti`.
Content block REQUIRED (the content of the box, or the control that bursts) - a blockless call raises.
- `animate:` (boolean) - default true - Turns the burst off; the content renders the same.
- `count:` (integer) - default 50 - How many pieces per burst.
- `spread:` (integer) - default 45 - The burst's spread, in degrees.
- `trigger:` (symbol) - one of load|click, default "load" - load bursts once inside the box; click bursts from the control.
- PART `magicui-confetti` - The box the burst fills (load), or the wrapper around the control (click) | states: data-trigger=load|click (always - when it bursts)
- RULE: Confetti decorates a moment the user caused; say what happened in text beside it.
- RULE: trigger: :click wraps one real button; trigger: :load wraps the content the box shows.
