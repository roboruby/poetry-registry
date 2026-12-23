# community_cult_ui_apple_pro_display_xdr - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_apple_pro_display_xdr (`cult_ui_apple_pro_display_xdr`)

Class: Community::CultUiAppleProDisplayXdr::Component - BEM block `community-cult_ui_apple_pro_display_xdr`.
- `initial_mode:` (symbol) - one of grading|wallpaper|photo|gradient, default "wallpaper" - The built-in screen shown first: grading, wallpaper, photo or gradient.
- `label:` (string) - default "Apple Studio Display" - The display's accessible name.
- `wallpaper_src:` (string) - The wallpaper screen's image address; without it the screen shows the wallpaper's colours.
- PART `cult-ui-apple-pro-display-xdr` - The display and its stand, never wider than its container (752px at most) | states: data-mode=grading|wallpaper|photo|gradient (always - the built-in screen shown)
- PART `cult-ui-apple-pro-display-xdr-figure` - The display; hovering it lights a glow in the screen's colour
- PART `cult-ui-apple-pro-display-xdr-frame` - The brushed aluminium frame
- PART `cult-ui-apple-pro-display-xdr-bezel` - The black bezel around the screen
- PART `cult-ui-apple-pro-display-xdr-camera` - The camera and its light; hovering it blinks the light | states: data-led (the light is on (700 ms after the pointer arrives))
- PART `cult-ui-apple-pro-display-xdr-screen` - The 16:9 screen
- PART `cult-ui-apple-pro-display-xdr-view` - What the screen shows: the built-in screens or the content block
- PART `cult-ui-apple-pro-display-xdr-pane` - One built-in screen; the ones not shown are hidden | states: data-screen=grading|wallpaper|photo|gradient (always - which screen)
- PART `cult-ui-apple-pro-display-xdr-cycle` - The button over the screen that shows the next screen
- PART `cult-ui-apple-pro-display-xdr-face` - A dock tile's face, in its app's colour | states: data-app=finder|calendar|safari|claude|zoom|figma|spotify|discord|app-store|downloads (always - the app)
- PART `cult-ui-apple-pro-display-xdr-stand` - The stand: the hinge, the column and the foot
- PART `cult-ui-apple-pro-display-xdr-neck` - The stand's column, holding the cable opening (a button named in a tooltip)
- WIRING root: `community--cult-ui-apple-pro-display-xdr` registers; values mode
- WIRING cycle: `community--cult-ui-apple-pro-display-xdr` actions cycle on click; targets cycle
- WIRING camera: `community--cult-ui-apple-pro-display-xdr` actions blink on mouseenter; targets camera
- WIRING pane: `community--cult-ui-apple-pro-display-xdr` targets pane
- RULE: The display is a picture of hardware in its own colours; it is never wider than its container, 752px at most, and a width class sizes it.
- RULE: wallpaper_src: is the wallpaper screen's image address; without it the wallpaper screen shows the wallpaper's colours as a gradient.
- RULE: A content block replaces the four built-in screens and the dock and fills the 16:9 screen; give it its own background.
