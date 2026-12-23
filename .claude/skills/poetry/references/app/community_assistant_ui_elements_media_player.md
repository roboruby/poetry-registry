# community_assistant_ui_elements_media_player - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_media_player (`assistant_ui_elements_media_player`)

Class: Community::AssistantUiElementsMediaPlayer::Component - BEM block `community-assistant_ui_elements_media_player`.
- `artwork:` (string) - Audio: a square picture before the button.
- `duration_ms:` (integer) - The length in milliseconds, shown until the file's metadata loads.
- `media:` (symbol) - one of audio|video, default "audio" - audio or video.
- `media_origins:` (any) - Origins the player may fetch from before play is pressed, such as ["https://media.example.com"]; ["*"] is every one.
- `poster:` (string) - Video: the still shown before it plays.
- `ratio:` (string) - one of 16:9|4:3|1:1|9:16|auto, default "16:9" - Video: 16:9, 4:3, 1:1, 9:16 or auto.
- `src:` (string) - required - The media file.
- `title:` (string) - The player's name, shown and used in the button's label.
- PART `assistant-ui-elements-media-player` - The root, data-media audio or video | states: data-armed (true once play was pressed on a held source (set in the browser))
- PART `assistant-ui-elements-media-player-toggle` - The audio play/pause button
- PART `assistant-ui-elements-media-player-seek` - The audio seek range
- PART `assistant-ui-elements-media-player-time` - The audio 'm:ss / m:ss' label
- PART `assistant-ui-elements-media-player-frame` - The video frame
- PART `assistant-ui-elements-media-player-start` - The play button over a held video
- PART `assistant-ui-elements-media-player-meta` - The video title and length
- WIRING root: `community--assistant-ui-elements-media-player` registers; values duration_ms (if), play_label, pause_label, src (if held?)
- WIRING start: `community--assistant-ui-elements-media-player` actions start on click; targets start
- WIRING audio: `community--assistant-ui-elements-media-player` actions loaded on loadedmetadata, tick on timeupdate, played on play, paused on pause, errored on error; targets media
- WIRING video: `community--assistant-ui-elements-media-player` actions loaded on loadedmetadata, tick on timeupdate, played on play, paused on pause, errored on error; targets media
- WIRING toggle: `community--assistant-ui-elements-media-player` actions toggle on click; targets toggle
- WIRING play_icon: `community--assistant-ui-elements-media-player` targets playIcon
- WIRING pause_icon: `community--assistant-ui-elements-media-player` targets pauseIcon
- WIRING seek: `community--assistant-ui-elements-media-player` actions seek on input; targets seek
- WIRING time: `community--assistant-ui-elements-media-player` targets time
- WIRING length: `community--assistant-ui-elements-media-player` targets length
- WIRING meta: `community--assistant-ui-elements-media-player` targets meta
- WIRING error: `community--assistant-ui-elements-media-player` targets error
- RULE: media: is :audio (default) or :video. src: is the file; title: names it. duration_ms: shows a length until the file's metadata loads.
- RULE: artwork: is audio only, poster: and ratio: are video only.
- RULE: A src:, artwork: or poster: on another host is not fetched until play is pressed unless media_origins: lists its origin (["https://media.example.com"]; ["*"] lists every one). A path on the page's host, blob: and data: media always load.
