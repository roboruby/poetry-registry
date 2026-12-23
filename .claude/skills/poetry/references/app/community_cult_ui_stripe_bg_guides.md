# community_cult_ui_stripe_bg_guides - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_stripe_bg_guides (`cult_ui_stripe_bg_guides`)

Class: Community::CultUiStripeBgGuides::Component - BEM block `community-cult_ui_stripe_bg_guides`.
- `animated:` (boolean) - default true - Lets a glow travel along each active line.
- `animation_delay:` (float) - default 0.8 - Seconds each column waits after the one before it.
- `animation_duration:` (float) - default 62.0 - Seconds for a glow to cross its line.
- `column_count:` (integer) - default 4 - How many columns, so how many lines.
- `contained:` (boolean) - default false - Keeps the guides inside the component's box instead of pinning them to the viewport.
- `dark_mode:` (boolean) - default false - Draws the darker lines and a dark tail on the glow.
- `direction:` (symbol) - default "both" - top_to_bottom, bottom_to_top, both (starts below, then runs down) or random (top to bottom in the odd columns, bottom to top in the even).
- `easing:` (symbol) - default "spring" - linear, ease_in, ease_out, ease_in_out or spring (overshoots).
- `glow_color:` (string) - default "var(--accent)" - The glow's colour: any CSS colour, a theme token included.
- `glow_opacity:` (float) - default 0.4 - The glow's opacity, 0 to 1.
- `glow_size:` (string) - default "10vh" - The glow's length, any CSS length.
- `max_active_columns:` (integer) - default 3 - How many columns glow at once when randomize: is on.
- `min_column_width:` (string) - default "4rem" - The narrowest a column may be when responsive: is on.
- `random_interval:` (integer) - default 9000 - Milliseconds between one dealing of the columns and the next.
- `randomize:` (boolean) - default true - Moves the glow from some columns to others every random_interval: milliseconds.
- `responsive:` (boolean) - default false - Draws as many columns as fit min_column_width: wide.
- `solid_lines:` (any) - default [] - Which lines are solid instead of dashed, counted from 1.
- PART `cult-ui-stripe-bg-guides` - The positioned box the guides fill
- PART `cult-ui-stripe-bg-guides-layer` - The decorative layer: in the box when contained, else fixed to the viewport
- PART `cult-ui-stripe-bg-guides-grid` - The grid of columns, padded in from the layer's edges
- PART `cult-ui-stripe-bg-guides-column` - One column; data-active says whether its glow runs
- PART `cult-ui-stripe-bg-guides-line` - The 1 px line, dashed or solid, clipping its glow
- PART `cult-ui-stripe-bg-guides-glow` - The glow strip that travels along the line
- PART `cult-ui-stripe-bg-guides-content` - The content above the guides
- WIRING root: `community--cult-ui-stripe-bg-guides` registers; values column_count, solid_lines, animated, animation_duration, animation_delay, glow_color, glow_size, glow_opacity, randomize, random_interval, direction, easing, responsive, min_column_width, max_active_columns, dark_mode, contained
- WIRING grid: `community--cult-ui-stripe-bg-guides` targets grid
- RULE: Give it contained: true and a height with class: (h-[400px]) to keep the guides in their own box, with the block's content above them. The default pins them to the viewport behind the whole page.
- RULE: glow_color: takes any CSS colour, theme tokens such as var(--primary) included (the default is var(--accent)); the lines keep the original's colours, light unless dark_mode: true.
- RULE: Which columns glow is dealt in order, max_active_columns: at a time, every random_interval: milliseconds; under reduced motion nothing moves.
