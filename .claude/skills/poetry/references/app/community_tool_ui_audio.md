# community_tool_ui_audio - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_tool_ui_audio (`tool_ui_audio`)

Class: Community::ToolUiAudio::Component - BEM block `community-tool_ui_audio`.
- `variant:` (symbol) - one of full|compact, default "full" - full: artwork on top with a seek slider; compact: one row with a progress bar.
- `artwork:` (string) - An image URL: the cover above the full player, the thumbnail and backdrop of the compact one.
- `description:` (string) - A line under the title, such as the artist.
- `duration_ms:` (integer) - The length in milliseconds, shown until the file's own metadata loads.
- `src:` (string) - required - The audio file.
- `title:` (string) - The track's title.
- PART `tool-ui-audio` - The article root; data-playing while the track plays
- PART `tool-ui-audio-card` - The bordered card
- PART `tool-ui-audio-artwork` - The artwork
- PART `tool-ui-audio-seek` - The seek slider (full) or the progress bar (compact)
- PART `tool-ui-audio-toggle` - The round play and pause button
- WIRING root: `community--tool-ui-audio` registers; values play_label, pause_label; actions seek on poetry:slider:change
- WIRING audio: `community--tool-ui-audio` actions played on play, paused on pause, tick on timeupdate, measured on loadedmetadata, measured on durationchange; targets audio
- WIRING toggle: `community--tool-ui-audio` actions toggle on click; targets toggle
- WIRING current: `community--tool-ui-audio` targets current
- WIRING total: `community--tool-ui-audio` targets total
- WIRING progress: `community--tool-ui-audio` targets progress
- WIRING bar: `community--tool-ui-audio` targets bar
- RULE: src: is the audio file; artwork: an image URL shown beside or above it.
- RULE: duration_ms: lets the page show the length before the file's metadata loads.
