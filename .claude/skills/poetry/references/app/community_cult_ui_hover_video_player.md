# community_cult_ui_hover_video_player - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_hover_video_player (`cult_ui_hover_video_player`)

Class: Community::CultUiHoverVideoPlayer::Component - BEM block `community-cult_ui_hover_video_player`.
- `crop_bottom:` (float) - default 0.0 - Hides this percentage of the video's height at the bottom.
- `crop_top:` (float) - default 0.0 - Hides this percentage of the video's height at the top.
- `enable_controls:` (boolean) - default false - Shows the controls bar on hover and focus: play, mute, volume, picture in picture, progress.
- `loop:` (boolean) - default true - Plays again from the start at the end.
- `muted:` (boolean) - default false - Starts muted.
- `playback_range_start:` (float) - The second restart_on_paused: returns to; the start when blank.
- `playback_start_delay:` (integer) - default 0 - How long the pointer rests before the video plays, in ms.
- `preload:` (string) - one of auto|metadata|none, default "metadata" - How much of the video loads ahead: auto, metadata or none.
- `restart_on_paused:` (boolean) - default false - Leaving returns the video to its start.
- `thumbnail_src:` (string) - The image shown until the video plays.
- `video_src:` (string) - required - The video file, or a Vimeo address.
- `vimeo:` (boolean) - Plays video_src: in Vimeo's player; read from the address when blank.
Slots: hover_overlay (Shown over the video while the pointer rests on it.), paused_overlay (Shown over the video while it is paused and not hovered.), loading_overlay (Shown over the video while it loads.).
- PART `cult-ui-hover-video-player` - The player; data-hovering, data-touched, data-playing, data-loading, data-muted and data-pip while those hold
- PART `cult-ui-hover-video-player-video` - The video element
- PART `cult-ui-hover-video-player-frame` - Vimeo's player, for a Vimeo address
- PART `cult-ui-hover-video-player-thumbnail` - The thumbnail, faded out while the video plays
- PART `cult-ui-hover-video-player-hover-overlay` - The hover_overlay slot, shown on hover
- PART `cult-ui-hover-video-player-paused-overlay` - The paused_overlay slot, shown at rest
- PART `cult-ui-hover-video-player-loading-overlay` - The loading_overlay slot, shown while loading
- PART `cult-ui-hover-video-player-controls` - The controls bar, shown on hover, on focus and after a touch
- PART `cult-ui-hover-video-player-volume` - The mute button and the volume slider
- PART `cult-ui-hover-video-player-progress` - The progress slider
- WIRING root: `community--cult-ui-hover-video-player` registers; values src (unless vimeo?), delay, restart, range_start (if), muted, play_label, pause_label, mute_label, unmute_label, enter_pip_label, exit_pip_label; actions enter on pointerenter, leave on pointerleave, touch on pointerdown, slid on poetry:slider:change
- WIRING video: `community--cult-ui-hover-video-player` actions fetching on loadstart, fetched on loadeddata/suspend, canPlay on canplay, playing on playing, paused on pause, failed on error, progressed on timeupdate, volumeChanged on volumechange, pipChanged on enterpictureinpicture/leavepictureinpicture; targets video
- WIRING frame: `community--cult-ui-hover-video-player` actions framed on load; targets frame
- WIRING toggle: `community--cult-ui-hover-video-player` actions togglePlay on click; targets toggle
- WIRING mute: `community--cult-ui-hover-video-player` actions toggleMute on click; targets mute
- WIRING pip: `community--cult-ui-hover-video-player` actions togglePip on click; targets pip
- WIRING volume: `community--cult-ui-hover-video-player` targets volume
- WIRING progress: `community--cult-ui-hover-video-player` targets progress
- RULE: video_src: is the video file, or a Vimeo address (vimeo.com/<id> or player.vimeo.com/video/<id>), which plays in Vimeo's player.
- RULE: Size it with class: (aspect-video w-full by default). Browsers refuse to play sound before the visitor has clicked on the page: pass muted: true for a preview that always plays on hover.
- RULE: hover_overlay, paused_overlay and loading_overlay are slots shown over the video in those states.
