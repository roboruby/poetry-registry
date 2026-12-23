# community_magicui_iphone - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_iphone (`magicui_iphone`)

Class: Community::MagicuiIphone::Component - BEM block `community-magicui_iphone`.
- `src:` (string) - The screenshot shown on the screen.
- `video_src:` (string) - A muted looping video shown on the screen, in place of src:.
- PART `magicui-iphone` - The root at the phone's aspect ratio
- PART `magicui-iphone-screen` - The rounded screen area holding the image or video
- RULE: src: is a screenshot at the phone's portrait proportions; video_src: a short muted loop. Give one, or neither for a blank screen.
- RULE: The mockup is decoration: describe what the screen shows in nearby text when it matters.
