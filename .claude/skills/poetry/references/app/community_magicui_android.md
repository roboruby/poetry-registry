# community_magicui_android - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_android (`magicui_android`)

Class: Community::MagicuiAndroid::Component - BEM block `community-magicui_android`.
- `src:` (string) - The screenshot shown on the screen.
- `video_src:` (string) - A muted looping video shown on the screen, in place of src:.
- PART `magicui-android` - The root at the phone's aspect ratio
- PART `magicui-android-screen` - The rounded screen area holding the image or video
- RULE: src: is a screenshot at the phone's portrait proportions; video_src: a short muted loop. Give one, or neither for a blank screen.
- RULE: The mockup is decoration: describe what the screen shows in nearby text when it matters.
