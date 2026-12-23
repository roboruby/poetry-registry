# community_cult_ui_pixel_heading_word - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_pixel_heading_word (`cult_ui_pixel_heading_word`)

Class: Community::CultUiPixelHeadingWord::Component - BEM block `community-cult_ui_pixel_heading_word`.
- `cycle_interval:` (integer) - default 300 - Milliseconds between faces while hovering in cycle mode.
- `default_font_index:` (integer) - default 0 - The resting face by number, 0 to 4, when initial_font: is not given.
- `disable_cycling:` (boolean) - default false - Stops the timer and the key step in cycle mode; swapping still works.
- `disable_hover:` (boolean) - default false - Ignores hover, focus and the keys: the heading keeps its resting face.
- `heading_level:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h1" - The element the heading renders as, :h1 to :h6.
- `hover_font:` (symbol) - The face shown while hovered or focused; swaps to it. Not given: hovering cycles.
- `initial_font:` (symbol) - The resting face: :square, :grid, :circle, :triangle or :line.
- `show_label:` (boolean) - default false - Shows the face's name under the heading while it is active.
- `text:` (string) - The heading's words; the block's text when not given.
- PART `cult-ui-pixel-heading-word` - The column holding the heading and its label; class: sizes the type the heading inherits
- PART `cult-ui-pixel-heading-word-heading` - The heading, in the face its data-face names | states: data-state=active|idle (always - active while hovered or focused)
- PART `cult-ui-pixel-heading-word-label` - The polite live output naming the face; seen while the heading is active
- WIRING root: `community--cult-ui-pixel-heading-word` registers; values text, initial_font, default_font_index, hover_font, cycle_interval, show_label, disable_hover, disable_cycling, heading_level, labels; actions command on command
- WIRING heading: `community--cult-ui-pixel-heading-word` actions start on mouseenter, stop on mouseleave, activate on focus, deactivate on blur, step on keydown; targets heading
- WIRING label: `community--cult-ui-pixel-heading-word` targets label
- RULE: The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, --font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the original); where one is missing the heading's own font shows.
- RULE: Size the heading with class: on the root (text-5xl tracking-tight md:text-7xl); the heading inherits it.
- RULE: With an id:, controls on the page tune it at once: data-cult-ui-pixel-heading-word-for: the id and data-cult-ui-pixel-heading-word-option: an option's name (text, initial_font, default_font_index, hover_font, cycle_interval, show_label, disable_hover, disable_cycling, heading_level). A button with commandfor: the id and command: "--initial" or "--hover" (value: a face, or cycle for --hover) sets the resting face or the hover behavior, and wears aria-pressed.
