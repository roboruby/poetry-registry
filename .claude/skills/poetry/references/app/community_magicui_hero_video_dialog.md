# community_magicui_hero_video_dialog - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_hero_video_dialog (`magicui_hero_video_dialog`)

Class: Community::MagicuiHeroVideoDialog::Component - BEM block `community-magicui_hero_video_dialog`.
- `animation_style:` (symbol) - one of from_bottom|from_center|from_top|from_left|from_right|fade|top_in_bottom_out|left_in_right_out, default "from_center" - How the player enters and leaves: from_bottom, from_center, from_top, from_left, from_right, fade, top_in_bottom_out, left_in_right_out.
- `thumbnail_alt:` (string) - default "Video thumbnail" - The thumbnail's alt text.
- `thumbnail_src:` (string) - required - The thumbnail image's URL.
- `video_src:` (string) - required - The embed URL the player loads when the dialog opens.
- `video_title:` (string) - default "Hero Video player" - The player's title, also the dialog's accessible name.
- PART `magicui-hero-video-dialog` - The root around the thumbnail button and the dialog
- PART `magicui-hero-video-dialog-trigger` - The thumbnail button that opens the dialog (aria-expanded follows it)
- PART `magicui-hero-video-dialog-thumbnail` - The thumbnail image, dimmed on hover and focus
- PART `magicui-hero-video-dialog-play` - The frosted halo and gradient disc holding the play icon
- PART `magicui-hero-video-dialog-content` - The modal <dialog>: the full-screen dark, blurred backdrop | states: data-open (open); data-closed (closed or fading out (the server-rendered state))
- PART `magicui-hero-video-dialog-panel` - The 16:9 box that springs in with the animation style | states: data-animation (the entrance style, dashed (from-center))
- PART `magicui-hero-video-dialog-close` - The round close button above the player's top right corner
- PART `magicui-hero-video-dialog-frame` - The white-bordered, rounded frame around the player
- PART `magicui-hero-video-dialog-video` - The player iframe; its src is set while open and removed on close
- WIRING root: `community--magicui-hero-video-dialog` registers
- WIRING trigger: `community--magicui-hero-video-dialog` actions open on click; targets trigger
- WIRING content: `community--magicui-hero-video-dialog` actions close on cancel, close on click, closed on close; targets content
- WIRING video: `community--magicui-hero-video-dialog` targets video
- RULE: video_src: is an embed URL (a YouTube or Vimeo /embed/ address), http or https only.
- RULE: thumbnail_src: is the still the visitor presses; thumbnail_alt: describes it.
- RULE: animation_style: picks the entrance: from_bottom, from_center, from_top, from_left, from_right, fade, top_in_bottom_out, left_in_right_out.
