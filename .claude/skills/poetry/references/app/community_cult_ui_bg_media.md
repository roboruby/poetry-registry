# community_cult_ui_bg_media - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_bg_media (`cult_ui_bg_media`)

Class: Community::CultUiBgMedia::Component - BEM block `community-cult_ui_bg_media`.
- `alt:` (string) - default "" - The image's description; a video is hidden from assistive technology.
- `src:` (string) - required - The image or video URL.
- `type:` (symbol) - one of image|video, default "image" - image or video.
- `variant:` (symbol) - one of none|light|dark, default "light" - The veil over the media: none, light (white at 30%) or dark (black at 30%).
- PART `cult-ui-bg-media` - The positioned box that clips its media
- PART `cult-ui-bg-media-image` - The image, covering the box, its bottom right corner rounded
- PART `cult-ui-bg-media-video` - The muted video covering the box
- PART `cult-ui-bg-media-veil` - The light or dark layer over the media
- PART `cult-ui-bg-media-toggle` - The Pause/Play button at the box's bottom right
- WIRING root: `community--cult-ui-bg-media` registers
- WIRING video: `community--cult-ui-bg-media` actions sync on play, sync on pause; targets video
- WIRING toggle: `community--cult-ui-bg-media` actions toggle on click; targets toggle
- RULE: The box takes no children: it is the media and, for a video, its Pause/Play button. Give it a height with class: (h-[480px] max-h-none min-h-0) when the screen's height is not wanted.
- RULE: variant: is the veil over the media (none, light, dark; white or black at 30%). An image needs alt: unless it is decoration.
- RULE: A video is muted and plays inline; it starts paused under reduced motion. src: is a video URL that serves MP4.
