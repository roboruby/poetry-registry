# community_magicui_retro_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_retro_grid (`magicui_retro_grid`)

Class: Community::MagicuiRetroGrid::Component - BEM block `community-magicui_retro_grid`.
- `angle:` (float) - default 65 - How far the floor tilts away, in degrees (1 to 89).
- `cell_size:` (float) - default 60 - A grid square's side, in pixels.
- `dark_line_color:` (string) - default "var(--muted-foreground)" - The line color in dark mode, any CSS color.
- `light_line_color:` (string) - default "var(--muted-foreground)" - The line color in light mode, any CSS color.
- `opacity:` (float) - default 0.5 - The whole layer's opacity, 0 to 1.
- PART `magicui-retro-grid` - The absolute, clipped, non-interactive root filling its parent
- PART `magicui-retro-grid-projection` - The layer that sets the perspective
- PART `magicui-retro-grid-plane` - The layer tilted away by angle:
- PART `magicui-retro-grid-lines` - The oversized grid that scrolls toward the viewer
- PART `magicui-retro-grid-fade` - The gradient that fades the floor into the background at the top
- RULE: Decoration: place it inside a relative, overflow-hidden element; it fills that box behind the content, which needs relative or z-10 to sit above it.
- RULE: light_line_color: and dark_line_color: take any CSS color; leave them to follow the theme.
