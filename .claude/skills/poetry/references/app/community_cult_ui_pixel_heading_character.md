# community_cult_ui_pixel_heading_character - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_pixel_heading_character (`cult_ui_pixel_heading_character`)

Class: Community::CultUiPixelHeadingCharacter::Component - BEM block `community-cult_ui_pixel_heading_character`.
- `auto_play:` (boolean) - default false - Runs the faces from the start, with no hover or focus.
- `cycle_interval:` (integer) - default 150 - Milliseconds between one face and the next, per character.
- `default_font_index:` (integer) - default 0 - The face uniform starts on, 0 to 4: square, grid, circle, triangle, line.
- `heading_level:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h1" - The element the heading renders as, :h1 to :h6.
- `isolate:` (any) - Characters that never move, each to "sans" or "mono": { "x" => "sans" }.
- `mode:` (symbol) - one of uniform|multi|wave|random, default "multi" - How the faces spread and move: :uniform (one face for all, cycling), :multi (golden-ratio spread, each character cycling after the one before), :wave (the faces flow left to right) or :random (each character scrambles).
- `prefix:` (string) - Still text before the moving characters, followed by a space.
- `prefix_font:` (symbol) - default "none" - The prefix's face: :none (the heading's own) or a pixel face.
- `show_label:` (boolean) - default false - Shows the mode's name under the heading while it runs.
- `stagger_delay:` (integer) - default 50 - Milliseconds each character starts after the one before (multi, wave and random).
- `text:` (string) - The heading's words; the block's text when not given.
- PART `cult-ui-pixel-heading-character` - The column holding the heading and its label; class: sizes the type the heading inherits
- PART `cult-ui-pixel-heading-character-heading` - The heading, named by its whole text; it wears the face itself in uniform mode | states: data-state=active|idle (always - active while it runs); data-mode=uniform|multi|wave|random (always - the mode)
- PART `cult-ui-pixel-heading-character-prefix` - The still prefix (one span per character when isolate: is set)
- PART `cult-ui-pixel-heading-character-character` - One aria-hidden character, in the face its data-face names
- PART `cult-ui-pixel-heading-character-label` - The polite live output naming the mode, or uniform's face; seen while the heading runs
- WIRING root: `community--cult-ui-pixel-heading-character` registers; values text, mode, cycle_interval, stagger_delay, default_font_index, auto_play, show_label, prefix, prefix_font, isolate, heading_level, labels; actions command on command
- WIRING heading: `community--cult-ui-pixel-heading-character` actions start on mouseenter, stop on mouseleave, start on focus, stop on blur, step on keydown; targets heading
- WIRING label: `community--cult-ui-pixel-heading-character` targets label
- RULE: The faces are the host's fonts, never bundled: define --font-pixel-square, --font-pixel-grid, --font-pixel-circle, --font-pixel-triangle and --font-pixel-line (Geist Pixel's five faces in the original); where one is missing the heading's own font shows.
- RULE: Size the heading with class: on the root (text-5xl tracking-tight md:text-7xl); the heading inherits it.
- RULE: With an id:, controls on the page tune it at once: data-cult-ui-pixel-heading-character-for: the id and data-cult-ui-pixel-heading-character-option: an option's name (text, cycle_interval, stagger_delay, default_font_index, auto_play, show_label, prefix, prefix_font, heading_level; isolate, isolate_characters and isolate_font build isolate: from a switch, a field and a select). A button with commandfor: the id and command: "--mode" (value: the mode) or "--restart" starts it again.
