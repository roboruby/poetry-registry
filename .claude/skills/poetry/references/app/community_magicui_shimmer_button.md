# community_magicui_shimmer_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_shimmer_button (`magicui_shimmer_button`)

Class: Community::MagicuiShimmerButton::Component - BEM block `community-magicui_shimmer_button`.
- `background:` (string) - default "var(--foreground)" - The button's fill, any CSS color.
- `border_radius:` (string) - default "100px" - The corner radius, any CSS length.
- `shimmer_color:` (string) - default "var(--background)" - The spark's color, any CSS color.
- `shimmer_duration:` (string) - default "3s" - One slide of the spark across the button.
- `shimmer_size:` (string) - default "0.05em" - How far the backdrop is inset from the edge; the spark shows in the gap.
- `type:` (string) - default "button" - The button type.
- PART `magicui-shimmer-button` - The button root
- PART `magicui-shimmer-button-spark` - The container that clips the traveling spark
- RULE: The block is the label. Pass type: "submit" inside a form; the default is a plain button.
- RULE: background: and shimmer_color: take any CSS color and default to the theme's foreground and background, so the button inverts with the theme; shimmer_size: is the edge cut that frames the spark.
