# community_magicui_animated_gradient_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_gradient_text (`magicui_animated_gradient_text`)

Class: Community::MagicuiAnimatedGradientText::Component - BEM block `community-magicui_animated_gradient_text`.
- `color_from:` (string) - default "var(--chart-1)" - The gradient's start and end color, any CSS color.
- `color_to:` (string) - default "var(--chart-4)" - The gradient's middle color, any CSS color.
- `speed:` (float) - default 1.0 - Scales the background size; higher slides faster.
- PART `magicui-animated-gradient-text` - The inline text span with the sliding gradient fill
- RULE: Wrap a short phrase; the gradient is the text fill, so keep it to a few words.
- RULE: color_from: and color_to: take any CSS color and default to the theme's chart-1 and chart-4; pick two that differ in every theme. speed: higher is faster (the gradient also widens).
