# This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_bg_image_texture (`community_bg_image_texture`)

Class: Community::BgImageTexture::Component - BEM block `community-bg_image_texture`.
- `opacity:` (float) - default 0.5 - The texture's opacity, from 0 to 1.
- `src:` (string) - required - The texture image URL or asset path; it tiles across the box.
- PART `bg-image-texture` - The positioned root that holds the texture and the content
- PART `bg-image-texture-layer` - The decorative texture layer, tiled across the root
- PART `bg-image-texture-content` - The content above the texture
- RULE: The texture is decoration: it is hidden from assistive technology and never carries meaning.
- RULE: src: is a small seamless tile; it repeats in both directions. Keep opacity low enough for the content to stay legible.

## community_color_swatch (`community_color_swatch`)

Class: Community::ColorSwatch::Component - BEM block `community-color_swatch`.
- `size:` (symbol) - one of default|sm|lg, default "default", required
- `color:` (string) - The CSS color shown; none shows a slash.
- `disabled:` (boolean) - default false - Dims the swatch and ignores the pointer.
- `without_transparency:` (boolean) - default false - Shows a translucent color flat, without the checkerboard.
- PART `color-swatch` - The swatch itself, an image of the color | states: data-disabled (when disabled); data-size=default|sm|lg (always)
- RULE: color: is any CSS color; a swatch with none shows a slash meaning no color.
- RULE: A swatch is an image of a color, named for screen readers; put the color's name or value in visible text beside it when it matters.

## community_contribution_graph (`community_contribution_graph`)

Class: Community::ContributionGraph::Component - BEM block `community-contribution_graph`.
- `block_margin:` (integer) - default 4 - The gap between squares, in pixels.
- `block_radius:` (integer) - default 2 - A square's corner radius, in pixels.
- `block_size:` (integer) - default 12 - A square's side, in pixels.
- `data:` () - default [] - Days of activity: an array of { date:, count:, level: } hashes.
- `font_size:` (integer) - default 14 - The labels' font size, in pixels.
- `hide_footer:` (boolean) - default false - Leaves the total and the legend out.
- `hide_month_labels:` (boolean) - default false - Leaves the month labels out.
- `max_level:` (integer) - default 4 - The highest level; levels shade from 0 (none) to this.
- `total_count:` (integer) - The total shown in the footer; the sum of the counts when omitted.
- `week_start:` (integer) - default 0 - The first day of each column: 0 is Sunday, 1 Monday.
- PART `contribution-graph` - The root column: the calendar over the footer
- PART `contribution-graph-calendar` - The scrolling frame around the SVG grid
- PART `contribution-graph-block` - One day's square | states: data-level=0|1|2|3|4 (always - the day's level)
- PART `contribution-graph-footer` - The row holding the total and the legend
- PART `contribution-graph-total` - The total activity for the year
- PART `contribution-graph-legend` - The less-to-more scale of shades
- RULE: data: is one { date:, count:, level: } per day with activity; level runs 0 to max_level: and sets the shade.
- RULE: The graph names itself and each square for screen readers; say in the surrounding text what the activity is.

## community_feedback_bar (`community_feedback_bar`)

Class: Community::FeedbackBar::Component - BEM block `community-feedback_bar`.
- `dismiss_url:` (string) - Where the close button posts.
- `helpful_url:` (string) - Where the thumbs-up button posts.
- `not_helpful_url:` (string) - Where the thumbs-down button posts.
- `title:` (string) - required - The question the bar asks.
Slots: icon (A leading glyph before the title, such as a poetry_icon.).
- PART `feedback-bar` - The bordered root
- PART `feedback-bar-title` - The leading icon and the question
- PART `feedback-bar-rating` - The thumbs-up and thumbs-down buttons
- PART `feedback-bar-dismiss` - The close button, behind a divider
- RULE: Give each action a URL the answer posts to; an action without one renders as a plain button for your own wiring.
- RULE: title: is the question, short and specific to what is being rated.

## community_phone_mockup (`community_phone_mockup`)

Class: Community::PhoneMockup::Component - BEM block `community-phone_mockup`.
- `src:` (string) - The screenshot shown on the screen.
- `video_src:` (string) - A muted looping video shown on the screen, in place of src:.
- PART `phone-mockup` - The root at the phone's aspect ratio
- PART `phone-mockup-screen` - The rounded screen area holding the image or video
- RULE: src: is a screenshot at the phone's portrait proportions; video_src: a short muted loop. Give one, or neither for a blank screen.
- RULE: The mockup is decoration: describe what the screen shows in nearby text when it matters.

## community_scale_rating (`community_scale_rating`)

Class: Community::ScaleRating::Component - BEM block `community-scale_rating`.
- `disabled:` (boolean) - default false - Shows the scale dimmed and submits nothing.
- `high_label:` (string) - default "Extremely easy" - What the high end means.
- `legend:` (string) - required - The question the scale answers.
- `low_label:` (string) - default "Extremely difficult" - What the low end means.
- `max:` (integer) - default 10 - The top of the scale; it starts at 0.
- `name:` (string) - required - The form parameter the chosen number submits as.
- `required:` (boolean) - default false - The form will not submit without a choice.
- `value:` (integer) - The number already chosen, if any.
- PART `scale-rating` - The fieldset around the question and the scale | states: data-disabled (when disabled)
- PART `scale-rating-legend` - The question
- PART `scale-rating-ends` - The labels for the low and high ends
- PART `scale-rating-options` - The row of numbered radio buttons
- RULE: legend: is the question; it names the group for screen readers and shows above the scale.
- RULE: name: is the form parameter; the chosen number submits with the form.

## community_terminal_prompt (`community_terminal_prompt`)

Class: Community::TerminalPrompt::Component - BEM block `community-terminal_prompt`.
- `label:` (string) - default "Loading" - What a screen reader announces.
- `prompt:` (string) - default "~ %" - The prompt text before the cursor.
- PART `terminal-prompt` - The status root in the monospace font
- PART `terminal-prompt-cursor` - The blinking block cursor
- RULE: A loading indicator: label: says what is loading, for screen readers; the prompt and cursor are decoration.
- RULE: Remove it when the work finishes; it never carries the result.

## community_video_card (`community_video_card`)

Class: Community::VideoCard::Component - BEM block `community-video_card`.
- `autoplay:` (boolean) - default true - Starts playing, muted, when the page loads.
- `created_at:` () - When the video was published, a Time, Date or ISO 8601 string.
- `description:` (string) - A line or two below the frame.
- `duration_ms:` (integer) - The length, in milliseconds.
- `fit:` (symbol) - one of cover|contain, default "cover" - How the video fills the frame: cover or contain.
- `href:` (string) - The video's page, opened by Open; http and https only.
- `poster:` (string) - The still shown before the video plays.
- `ratio:` (string) - one of 16:9|4:3|1:1|9:16, default "16:9" - The frame's proportions: 16:9, 4:3, 1:1 or 9:16.
- `source:` (string) - Where the video is from, such as a site's name.
- `src:` (string) - required - The video file.
- `title:` (string) - The title over the frame.
- PART `video-card` - The article root
- PART `video-card-frame` - The frame holding the player and the overlay
- PART `video-card-overlay` - The title, Watch and Open, shown on hover and focus
- PART `video-card-meta` - The description, source, length and date
- WIRING root: `community--video-card` registers
- WIRING video: `community--video-card` actions played on play, paused on pause, volumeChanged on volumechange; targets video
- WIRING watch: `community--video-card` actions toggle on click
- RULE: src: is the video file; poster: the still shown before it plays. href: is the video's page and must be http or https.
- RULE: The video starts muted; autoplay: false waits for the viewer.

