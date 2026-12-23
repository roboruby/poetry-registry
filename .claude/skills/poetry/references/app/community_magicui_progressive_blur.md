# community_magicui_progressive_blur - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_progressive_blur (`magicui_progressive_blur`)

Class: Community::MagicuiProgressiveBlur::Component - BEM block `community-magicui_progressive_blur`.
- `blur_levels:` (any) - default [0.5, 1, 2, 4, 8, 16, 32, 64] - Blur radii in pixels, from the lightest to the heaviest.
- `height:` (string) - default "30%" - Height of the band (ignored for both, which fills the container).
- `position:` (string) - default "bottom" - Edge it sits on: top, bottom or both.
- PART `magicui-progressive-blur` - The pointer-transparent overlay
- PART `magicui-progressive-blur-layer` - One masked backdrop-blur band
- RULE: Put it inside a relatively positioned container, after the content it blurs.
- RULE: blur_levels: needs at least three radii; the original's eight are the default.
