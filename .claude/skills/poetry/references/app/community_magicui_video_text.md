# community_magicui_video_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_video_text (`magicui_video_text`)

Class: Community::MagicuiVideoText::Component - BEM block `community-magicui_video_text`.
- `autoplay:` (boolean) - default true - Whether the video starts by itself.
- `dominant_baseline:` (string) - default "middle" - SVG dominant-baseline.
- `font_family:` (string) - default "sans-serif" - Font family of the mask text.
- `font_size:` (string) - default "20" - Text size; a number means viewport-width units (vw), or any CSS length.
- `font_weight:` (string) - default "bold" - Font weight of the mask text.
- `loop:` (boolean) - default true - Whether the video loops.
- `muted:` (boolean) - default true - Whether the video is muted.
- `preload:` (string) - default "auto" - auto, metadata or none.
- `src:` (string) - The video address.
- `tag_name:` (string) - default "div" - The element to render (div, h1, ...).
- `text:` (string) - The words the video shows through; the block works too.
- `text_anchor:` (string) - default "middle" - SVG text-anchor.
- PART `magicui-video-text` - The root
- PART `magicui-video-text-mask` - The masked layer holding the video
- RULE: The element is size-full: put it in a parent with a height, or pass a height class.
- RULE: text: (or the block) is the mask and the accessible text; keep it short, one line.
