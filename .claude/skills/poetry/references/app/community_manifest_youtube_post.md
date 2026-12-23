# community_manifest_youtube_post - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_youtube_post (`manifest_youtube_post`)

Class: Community::ManifestYoutubePost::Component - BEM block `community-manifest_youtube_post`.
- `avatar:` (string) - A letter shown in the avatar, or an image address.
- `channel:` (string) - The channel name.
- `duration:` (string) - The length, like 15:42.
- `thumbnail:` (string) - The thumbnail's address.
- `time:` (string) - How long ago it was published, like 3 days ago.
- `title:` (string) - The video title.
- `verified:` (boolean) - default false - Shows the verified badge.
- `video_id:` (string) - The YouTube video id, played in an embed when the thumbnail is clicked.
- `views:` (string) - The formatted view count, like 12K.
- PART `manifest-youtube-post` - The bordered card
- PART `manifest-youtube-post-stage` - The 16:9 area holding the thumbnail or the player
- PART `manifest-youtube-post-info` - The avatar, title, channel, views and menu
- WIRING root: `community--manifest-youtube-post` registers
- WIRING stage: `community--manifest-youtube-post` targets stage
- WIRING play: `community--manifest-youtube-post` actions play on click
- RULE: views:, time: and duration: are shown as given; format them before passing ("12K", "3 days ago", "15:42").
- RULE: video_id: is the YouTube id; without it the card has no play button.
- RULE: avatar: is one letter, or an image address (http, https or a path).
