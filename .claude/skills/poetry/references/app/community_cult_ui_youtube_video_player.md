# community_cult_ui_youtube_video_player - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_youtube_video_player (`cult_ui_youtube_video_player`)

Class: Community::CultUiYoutubeVideoPlayer::Component - BEM block `community-cult_ui_youtube_video_player`.
- `backdrop_class:` (string) - Classes merged onto the backdrop behind the maximized card.
- `container_class:` (string) - Classes merged onto the card in the page.
- `controls_class:` (string) - Classes merged onto the corner that holds the maximize button.
- `default_expanded:` (boolean) - default false - Opens maximized once the page has loaded.
- `expand_button_class:` (string) - Classes merged onto the maximize button.
- `expanded_class:` (string) - Classes merged onto the card while maximized.
- `play_button_class:` (string) - Classes merged onto the play button.
- `play_icon_class:` (string) - Classes merged onto the play icon.
- `player_class:` (string) - Classes merged onto the 16:9 box that holds the thumbnail and the player.
- `thumbnail_class:` (string) - Classes merged onto the box behind the thumbnail.
- `thumbnail_image_class:` (string) - Classes merged onto the thumbnail image.
- `thumbnail_src:` (string) - An image in place of YouTube's thumbnail.
- `title:` (string) - Shown under the play button; the thumbnail's alt text and the player's title.
- `title_class:` (string) - Classes merged onto the title.
- `video_id:` (string) - required - The video's id, its watch address (youtube.com/watch?v=<id>) or its short address (youtu.be/<id>).
- PART `cult-ui-youtube-video-player` - The root, holding the card's space in the page; data-playing once the video plays, data-expanded while maximized, data-lifted while the card is out of the page
- PART `cult-ui-youtube-video-player-card` - The card, a manual popover the controller lifts into the top layer
- PART `cult-ui-youtube-video-player-player` - The 16:9 box holding the thumbnail, the overlay and the player
- PART `cult-ui-youtube-video-player-thumbnail` - The box behind the thumbnail
- PART `cult-ui-youtube-video-player-image` - The thumbnail image
- PART `cult-ui-youtube-video-player-overlay` - The play button and the title
- PART `cult-ui-youtube-video-player-title` - The title under the play button
- PART `cult-ui-youtube-video-player-template` - The YouTube player, held until Play
- PART `cult-ui-youtube-video-player-controls` - The corner holding the maximize button
- PART `cult-ui-youtube-video-player-press` - The maximize button's wrapper, scaled on hover and press
- PART `cult-ui-youtube-video-player-turn` - The maximize button's icons, a half turn while maximized
- PART `cult-ui-youtube-video-player-backdrop` - The blurred backdrop behind the maximized card; a click minimizes
- WIRING root: `community--cult-ui-youtube-video-player` registers; values start_expanded (if default_expanded), card_inline, card_expanded, title_inline (if title?), title_expanded (if title?), maximize_label, minimize_label; actions holdMorph on turbo:before-morph-element
- WIRING card: `community--cult-ui-youtube-video-player` targets card
- WIRING player: `community--cult-ui-youtube-video-player` targets player
- WIRING title: `community--cult-ui-youtube-video-player` targets title
- WIRING template: `community--cult-ui-youtube-video-player` targets frame
- WIRING play: `community--cult-ui-youtube-video-player` actions play on click
- WIRING expand: `community--cult-ui-youtube-video-player` actions toggle on click; targets expand
- WIRING backdrop: `community--cult-ui-youtube-video-player` actions minimize on click; targets backdrop
- RULE: video_id: is a YouTube video's id, its watch address (youtube.com/watch?v=<id>) or its short address (youtu.be/<id>).
- RULE: thumbnail_src: replaces YouTube's thumbnail; the image is the host's own.
- RULE: Each *_class: option merges classes onto one part; class: sizes the root.
