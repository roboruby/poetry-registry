# community_magicui_shine_border - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_shine_border (`magicui_shine_border`)

Class: Community::MagicuiShineBorder::Component - BEM block `community-magicui_shine_border`.
- `border_width:` (integer) - default 1 - Width of the border in pixels.
- `duration:` (integer) - default 14 - Seconds for one sweep.
- `shine_color:` (any) - default "var(--foreground)" - A CSS color, or a list of colors.
- PART `magicui-shine-border` - The masked gradient ring filling its container
- RULE: The parent must be position: relative with a border radius; the shine fills it and copies the radius.
- RULE: shine_color: takes one CSS color or a list; the default follows the theme's foreground.
