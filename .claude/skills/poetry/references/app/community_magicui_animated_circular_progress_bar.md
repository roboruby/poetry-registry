# community_magicui_animated_circular_progress_bar - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_circular_progress_bar (`magicui_animated_circular_progress_bar`)

Class: Community::MagicuiAnimatedCircularProgressBar::Component - BEM block `community-magicui_animated_circular_progress_bar`.
- `indicator_class:` (string) - Classes merged onto the filled arc, such as a stroke-* token (caller classes win).
- `label:` (string) - default "Progress" - The progressbar's accessible name.
- `max:` (float) - default 100 - The range's upper bound; must exceed min:.
- `min:` (float) - default 0 - The range's lower bound.
- `track_class:` (string) - Classes merged onto the faint arc for the rest of the range (caller classes win).
- `value:` (float) - required - The current value, within min:..max:.
- PART `magicui-animated-circular-progress-bar` - The progressbar root, a square the gauge fills
- PART `magicui-animated-circular-progress-bar-track` - The faint arc for the rest of the range; shown while the value is 90 percent or less
- PART `magicui-animated-circular-progress-bar-indicator` - The filled arc for the value, clockwise from twelve o'clock
- PART `magicui-animated-circular-progress-bar-value` - The whole-number percentage in the middle | states: data-current-value (always - the percentage shown)
- WIRING root: `community--magicui-animated-circular-progress-bar` registers; values value, min, max; actions command on command
- WIRING track: `community--magicui-animated-circular-progress-bar` targets track
- WIRING indicator: `community--magicui-animated-circular-progress-bar` targets indicator
- WIRING value: `community--magicui-animated-circular-progress-bar` targets number
- RULE: value: is measured within min:..max: (0 to 100 by default) and shows as a whole percentage; the server draws the arcs.
- RULE: label: names the progressbar for screen readers. Recolor the arcs with a stroke-* token through indicator_class: and track_class:, never a raw color.
- RULE: Update the value through a Turbo morph to let the arcs glide; a replaced element shows the new value at once.
- RULE: On the client, a button with commandfor: the gauge's id and command: "--increment", "--decrement" or "--cycle" moves it by the button's value; a host's own script writes the controller's value.
