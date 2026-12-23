# community_cult_ui_apple_iphone17_pro - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_apple_iphone17_pro (`cult_ui_apple_iphone_17_pro`)

Class: Community::CultUiAppleIphone17Pro::Component - BEM block `community-cult_ui_apple_iphone17_pro`.
- `battery_level:` (integer) - default 94 - The battery's charge, 0 to 100.
- `frame_color:` (symbol) - one of graphite|silver|gold|blue, default "graphite" - The frame's finish: graphite, silver, gold or blue.
- `island_label:` (string) - default "Dynamic Island" - The island button's accessible name.
- `island_size:` (symbol) - one of default|compact|expanded|large|ultra, default "default" - The island's size at first: default, compact, expanded, large or ultra.
- `island_steps:` (any) - default ["default", "expanded"] - The sizes a click steps through, in order; a size not listed steps to the first.
- `show_home_indicator:` (boolean) - default true - Draws the bar at the bottom of the screen.
- `show_status_bar:` (boolean) - default true - Draws the time, signal, Wi-Fi and battery.
- `signal_strength:` (integer) - default 2 - The signal bars drawn solid, 0 to 4.
- `time:` (string) - default "9:41" - The time in the status bar.
Slots: island_content (What the island shows at expanded, large and ultra in place of the music player; decoration inside the island's button, so no controls.).
- PART `cult-ui-apple-iphone17-pro` - The phone, min(700px, 85vh) tall at the phone's proportions and never wider than its container; a width class sizes it | states: data-frame-color=graphite|silver|gold|blue (always - the finish)
- PART `cult-ui-apple-iphone17-pro-frame` - The titanium frame, painted with the finish's gradient
- PART `cult-ui-apple-iphone17-pro-bezel` - The black bezel inside the frame
- PART `cult-ui-apple-iphone17-pro-screen` - The white screen; a click on it steps the island
- PART `cult-ui-apple-iphone17-pro-status-bar` - The time, signal bars, Wi-Fi and battery
- PART `cult-ui-apple-iphone17-pro-island` - The Dynamic Island, a button that steps its size | states: data-size=default|compact|expanded|large|ultra (always - the island's size); data-content=expanded|large|ultra (the content size shown last (kept while it fades out))
- PART `cult-ui-apple-iphone17-pro-camera` - The camera lens, shown at default and compact
- PART `cult-ui-apple-iphone17-pro-content` - The island's content, shown at expanded, large and ultra
- PART `cult-ui-apple-iphone17-pro-body` - The content block, below the status bar
- PART `cult-ui-apple-iphone17-pro-power-button` - The button on the right side
- PART `cult-ui-apple-iphone17-pro-rail-button` - The action button and the two volume buttons on the left
- PART `cult-ui-apple-iphone17-pro-highlight` - The light across the frame, over everything
- WIRING root: `community--cult-ui-apple-iphone-17-pro` registers; values size, steps, frame_color; actions command on command
- WIRING screen: `community--cult-ui-apple-iphone-17-pro` actions step on click; targets screen
- WIRING island: `community--cult-ui-apple-iphone-17-pro` targets island
- RULE: The content block is the screen below the status bar: it sits on white with black text in every scheme, so give its text fixed dark colours (text-black/55), not theme tokens.
- RULE: island_steps: lists the sizes a click on the screen or the island steps through (default, compact, expanded, large, ultra). An element with data-cult-ui-apple-iphone-17-pro-for: the phone's id shows the size.
- RULE: Buttons with commandfor: the phone's id and command: "--frame-color" (value graphite, silver, gold, blue) or "--island-size" set it and carry aria-pressed for the current one.
- RULE: with_island_content replaces the music player the larger sizes show; it sits inside the island's button, so it holds no links or controls.
