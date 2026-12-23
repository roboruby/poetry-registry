# community_magicui_safari - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_safari (`magicui_safari`)

Class: Community::MagicuiSafari::Component - BEM block `community-magicui_safari`.
- `mode:` (string) - default "default" - default shows the toolbar buttons, simple only the address bar.
- `src:` (string) - The screenshot shown in the page area.
- `url:` (string) - The address shown in the address bar.
- `video_src:` (string) - A muted looping video shown in the page area, in place of src:.
- PART `magicui-safari` - The root at the browser's aspect ratio
- PART `magicui-safari-screen` - The page area holding the image or video
- RULE: src: is a screenshot at the window's 1200 x 700 proportions; video_src: a short muted loop. Give one, or neither for a blank page.
- RULE: mode: :simple drops the toolbar buttons and keeps only the address bar. The mockup is decoration: describe the screen in nearby text.
