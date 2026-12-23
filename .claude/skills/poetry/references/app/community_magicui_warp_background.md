# community_magicui_warp_background - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_warp_background (`magicui_warp_background`)

Class: Community::MagicuiWarpBackground::Component - BEM block `community-magicui_warp_background`.
- `beam_delay_max:` (float) - default 3.0 - Longest start delay, seconds.
- `beam_delay_min:` (float) - default 0.0 - Shortest start delay, seconds.
- `beam_duration:` (float) - default 3.0 - How long a beam takes to run the wall, seconds.
- `beam_size:` (integer) - default 5 - A beam's width and the grid cell, as a percent of the wall.
- `beams_per_side:` (integer) - default 3 - How many beams run on each wall.
- `grid_color:` (string) - default "var(--border)" - The grid lines' colour, any CSS colour.
- `perspective:` (integer) - default 100 - The tunnel's perspective, in pixels; smaller is deeper.
- `seed:` (integer) - default 1 - Seed for the beams, so renders are stable.
- PART `magicui-warp-background` - The bordered root that holds the tunnel and the content
- PART `magicui-warp-background-stage` - The clipped perspective stage behind the content
- PART `magicui-warp-background-side` - One grid wall of the tunnel | states: data-side=top|bottom|left|right
- PART `magicui-warp-background-beam` - One coloured beam running along a wall
- PART `magicui-warp-background-content` - The foreground content
- RULE: Wrap the foreground content in the block; the tunnel is decoration behind it and ignores pointer events.
- RULE: The root carries p-20 like the original; pass class: to change the padding and size, and seed: for another beam layout.
