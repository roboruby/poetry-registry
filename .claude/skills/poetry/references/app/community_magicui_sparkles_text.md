# community_magicui_sparkles_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_sparkles_text (`magicui_sparkles_text`)

Class: Community::MagicuiSparklesText::Component - BEM block `community-magicui_sparkles_text`.
- `color_first:` (string) - default "var(--chart-1)" - One of the two star colors, any CSS color.
- `color_second:` (string) - default "var(--chart-4)" - The other star color, any CSS color.
- `seed:` (integer) - default 7 - Picks the first star layout; the same seed always draws the same first stars.
- `sparkles_count:` (integer) - default 10 - How many stars twinkle around the text.
- PART `magicui-sparkles-text` - The text block
- PART `magicui-sparkles-text-star` - One twinkling star; the controller moves it when its life is over
- WIRING root: `community--magicui-sparkles-text` registers; values first, second
- WIRING star: `community--magicui-sparkles-text` targets star
- RULE: Wrap a short heading or phrase; the size comes from class: (text-6xl by default).
- RULE: color_first: and color_second: take any CSS color and default to the theme's chart-1 and chart-4. seed: picks the first star layout; the stars then move on their own.
