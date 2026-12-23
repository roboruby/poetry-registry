# community_magicui_blur_fade - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_blur_fade (`magicui_blur_fade`)

Class: Community::MagicuiBlurFade::Component - BEM block `community-magicui_blur_fade`.
- `blur:` (string) - default "6px" - How blurred it starts, a CSS length.
- `delay:` (float) - default 0.0 - Seconds to wait before it starts (after the original's 40 ms).
- `direction:` (symbol) - one of up|down|left|right, default "down" - Which way it moves: up, down, left or right.
- `duration:` (float) - default 0.4 - How long the fade takes, in seconds.
- `in_view:` (boolean) - default false - Waits until the content scrolls into view, once.
- `in_view_margin:` (string) - default "-50px" - The viewport margin for in_view, in px or %; negative waits until it is further in.
- `offset:` (float) - default 6.0 - How far the content travels, in pixels.
- PART `magicui-blur-fade` - The wrapper that fades in; its content keeps its own layout | states: data-hidden (in_view only, while the controller holds a fade that has not come into view) | vars: --magicui-blur-fade-duration (how long the fade takes); --magicui-blur-fade-delay (the wait before the fade and offset start); --magicui-blur-fade-x (the starting horizontal offset); --magicui-blur-fade-y (the starting vertical offset); --magicui-blur-fade-blur (the starting blur)
- WIRING root: `community--magicui-blur-fade` (if in_view) registers; values margin
- RULE: An entrance for content that is already on the page: it never hides anything for good, and the content reads the same without it.
- RULE: Stagger a list by raising delay: per item (0.05 s steps); keep the total under a second.
