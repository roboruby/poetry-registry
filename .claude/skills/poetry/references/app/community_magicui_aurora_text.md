# community_magicui_aurora_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_aurora_text (`magicui_aurora_text`)

Class: Community::MagicuiAuroraText::Component - BEM block `community-magicui_aurora_text`.
- `colors:` (any) - default ["#FF0080", "#7928CA", "#0070F3", "#38bdf8"] - CSS colors of the gradient, in order; the first repeats at the end.
- `speed:` (float) - default 1.0 - Animation speed multiplier.
- PART `magicui-aurora-text` - The inline-block root
- PART `magicui-aurora-text-fill` - The painted, animated gradient copy
- RULE: Inline decoration for a few words: colors: takes any CSS colors (the original's pink to sky by default; pass var(--chart-1) and its like to follow the theme), speed: scales the drift (2 is twice as fast).
- RULE: The text is the block content; keep it short, the effect is the emphasis.
