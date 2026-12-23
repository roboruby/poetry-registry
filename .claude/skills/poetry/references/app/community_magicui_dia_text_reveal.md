# community_magicui_dia_text_reveal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_dia_text_reveal (`magicui_dia_text_reveal`)

Class: Community::MagicuiDiaTextReveal::Component - BEM block `community-magicui_dia_text_reveal`.
- `colors:` (any) - CSS colours across the moving band; the original's five Dia colours by default.
- `delay:` (float) - default 0.0 - Seconds before the sweep starts.
- `duration:` (float) - default 1.5 - One sweep, in seconds.
- `fixed_width:` (boolean) - default false - With several texts, holds the widest one's width instead of animating it.
- `once:` (boolean) - default true - Sweeps on the first entry only; false replays on every entry.
- `repeat:` (boolean) - default false - Replays the sweep, advancing to the next text each time.
- `repeat_delay:` (float) - default 0.5 - Seconds between sweeps with repeat: true.
- `start_on_view:` (boolean) - default true - Waits until the text scrolls into view.
- `text:` (any) - required - The text, or an array of texts to rotate with repeat: true.
- `text_color:` (string) - default "var(--foreground)" - The CSS colour the text settles on.
- PART `magicui-dia-text-reveal` - The text, its glyphs clipped to the moving gradient | states: data-hidden (while the controller holds a sweep that has not come into view); data-multi (when there are several texts to rotate) | vars: --magicui-dia-text-reveal-gradient (the gradient, built from colors: and text_color:); --magicui-dia-text-reveal-pos (the band's centre, from -17% to 117%); --magicui-dia-text-reveal-duration (one sweep); --magicui-dia-text-reveal-delay (the wait before it)
- WIRING root: `community--magicui-dia-text-reveal` (if controlled?) registers; values texts, repeat, repeat_delay, start_on_view, once, fixed_width
- RULE: Short text only: a word or a heading line. It inherits the surrounding type.
- RULE: Several texts rotate only with repeat: true; the first one is what renders on the server.
