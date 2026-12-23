# community_cult_ui_mac_screen - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_mac_screen (`cult_ui_mac_screen`)

Class: Community::CultUiMacScreen::Component - BEM block `community-cult_ui_mac_screen`.
- `alt:` (string) - default "Screen content" - The screen image's description.
- `frame_alt:` (string) - default "Classic Macintosh Computer" - The Mac picture's description.
- `frame_src:` (string) - required - The picture of the Macintosh.
- `src:` (string) - required - The image or GIF shown on the Mac's screen.
- PART `cult-ui-mac-screen` - The root around the Mac picture
- PART `cult-ui-mac-screen-frame` - The Mac picture
- PART `cult-ui-mac-screen-display` - The clipped box over the Mac's screen
- PART `cult-ui-mac-screen-image` - The image on the screen
- RULE: frame_src: is the picture of the Mac, with its screen at 35.6% from the left and 22.27% from the top; supply your own asset.
- RULE: src: is the image or GIF shown on the screen; a GIF keeps playing under reduced motion.
