# community_tool_ui_video - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_video (`tool_ui_video`)

Class: Community::ToolUiVideo::Component - BEM block `community-tool_ui_video`.
- `autoplay:` (boolean) - default true - Starts playing, muted, when the page loads.
- `created_at:` (any) - When the video was published, a Time, Date or ISO 8601 string.
- `description:` (string) - A line or two below the frame.
- `duration_ms:` (integer) - The length, in milliseconds.
- `fit:` (symbol) - one of cover|contain, default "cover" - How the video fills the frame: cover or contain.
- `href:` (string) - The video's page, opened by Open; http and https only.
- `poster:` (string) - The still shown before the video plays.
- `ratio:` (string) - one of 16:9|4:3|1:1|9:16, default "16:9" - The frame's proportions: 16:9, 4:3, 1:1 or 9:16.
- `source:` (string) - Where the video is from, such as a site's name.
- `src:` (string) - required - The video file.
- `title:` (string) - The title over the frame.
- PART `tool-ui-video` - The article root
- PART `tool-ui-video-frame` - The frame holding the player and the overlay
- PART `tool-ui-video-overlay` - The title, Watch and Open, shown on hover and focus
- PART `tool-ui-video-meta` - The description, source, length and date
- WIRING root: `community--tool-ui-video` registers
- WIRING video: `community--tool-ui-video` actions played on play, paused on pause, volumeChanged on volumechange; targets video
- WIRING watch: `community--tool-ui-video` actions toggle on click
- RULE: src: is the video file; poster: the still shown before it plays. href: is the video's page and must be http or https.
- RULE: The video starts muted; autoplay: false waits for the viewer.
