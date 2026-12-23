# community_cult_ui_tabs_illustration_vercel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_tabs_illustration_vercel (`cult_ui_tabs_illustration_vercel`)

Class: Community::CultUiTabsIllustrationVercel::Component - BEM block `community-cult_ui_tabs_illustration_vercel`.
- `active:` (string) - The id of the feature shown first; the first feature when blank.
- `features:` (any) - The features, each { id:, title:, description:, badge: }; the id (text, image or video) picks the panel it shows. Default: the original's three.
- `reply:` (string) - The words the Text panel streams (default: the original's reply).
- `title:` (string) - The heading (default: Generate anything).
- PART `cult-ui-tabs-illustration-vercel` - The section: its own light grey, the two halves inside | vars: --cult-ui-tabs-illustration-vercel-bg (the section's ground and the globe's disc); --cult-ui-tabs-illustration-vercel-grid (the globe's wire); --cult-ui-tabs-illustration-vercel-badge (the badge's blue); --cult-ui-tabs-illustration-vercel-shadow (the bubble's and avatar's shadow)
- PART `cult-ui-tabs-illustration-vercel-layout` - The two halves: side by side from 48rem, stacked below
- PART `cult-ui-tabs-illustration-vercel-intro` - The left half: the heading and the features
- PART `cult-ui-tabs-illustration-vercel-title` - The heading
- PART `cult-ui-tabs-illustration-vercel-features` - The list of features
- PART `cult-ui-tabs-illustration-vercel-feature` - One feature: its button and its description
- PART `cult-ui-tabs-illustration-vercel-tab` - A feature's button: it shows the feature and its panel | states: data-state=active|inactive (always)
- PART `cult-ui-tabs-illustration-vercel-tab-row` - The button's title and badge
- PART `cult-ui-tabs-illustration-vercel-tab-title` - The feature's title
- PART `cult-ui-tabs-illustration-vercel-badge` - The feature's badge, in the original's blue
- PART `cult-ui-tabs-illustration-vercel-track` - The bar under the shown feature's title
- PART `cult-ui-tabs-illustration-vercel-drain` - The bar's fill: it drains over six seconds, then the next feature comes in
- PART `cult-ui-tabs-illustration-vercel-description` - A feature's description, open under its button when shown | states: data-state=open|closed (always)
- PART `cult-ui-tabs-illustration-vercel-description-body` - The description's clipping box
- PART `cult-ui-tabs-illustration-vercel-description-text` - The description's words
- PART `cult-ui-tabs-illustration-vercel-divider` - The line between the two halves
- PART `cult-ui-tabs-illustration-vercel-stage` - The right half: the shown feature's panel
- PART `cult-ui-tabs-illustration-vercel-panel` - One feature's panel, hidden unless it is shown | states: data-kind=text|image|video|none (always)
- PART `cult-ui-tabs-illustration-vercel-shell` - The avatar and the bubble beside it
- PART `cult-ui-tabs-illustration-vercel-avatar` - The model's mark in its tile
- PART `cult-ui-tabs-illustration-vercel-avatar-icon` - The mark
- PART `cult-ui-tabs-illustration-vercel-bubble` - The chat bubble and its tail
- PART `cult-ui-tabs-illustration-vercel-surface` - The bubble's rounded card
- PART `cult-ui-tabs-illustration-vercel-tail` - The bubble's tail
- PART `cult-ui-tabs-illustration-vercel-reply-frame` - Text: the 16:9 box the reply sits in
- PART `cult-ui-tabs-illustration-vercel-reply-box` - Text: the reply's clipping box
- PART `cult-ui-tabs-illustration-vercel-reply` - Text: the reply, fading out under a mask
- PART `cult-ui-tabs-illustration-vercel-words` - Text: the whole reply, for a screen reader
- PART `cult-ui-tabs-illustration-vercel-stream` - Text: the reply as far as it has streamed
- PART `cult-ui-tabs-illustration-vercel-caret` - Text: the blinking caret while the reply streams
- PART `cult-ui-tabs-illustration-vercel-canvas` - Image: the 16:9 box the globe sits in
- PART `cult-ui-tabs-illustration-vercel-globe` - Image: the wireframe globe and its trails
- PART `cult-ui-tabs-illustration-vercel-progress` - Image: the box of the bar under the globe
- PART `cult-ui-tabs-illustration-vercel-progress-track` - Image: the bar's track
- PART `cult-ui-tabs-illustration-vercel-progress-fill` - Image: the bar's fill, eight seconds from empty to full
- PART `cult-ui-tabs-illustration-vercel-screen` - Video: the 16:9 box of the bars and the clock
- PART `cult-ui-tabs-illustration-vercel-wave` - Video: the 32 bars
- PART `cult-ui-tabs-illustration-vercel-bar` - Video: one bar
- PART `cult-ui-tabs-illustration-vercel-timeline` - Video: the clock, its line and the length
- PART `cult-ui-tabs-illustration-vercel-clock` - Video: the clock, 0:00 to 0:11 and again
- PART `cult-ui-tabs-illustration-vercel-timeline-track` - Video: the line's track
- PART `cult-ui-tabs-illustration-vercel-elapsed` - Video: the line's fill
- PART `cult-ui-tabs-illustration-vercel-length` - Video: the length, 0:12
- WIRING root: `community--cult-ui-tabs-illustration-vercel` registers
- WIRING tab: `community--cult-ui-tabs-illustration-vercel` actions select on click; targets tab
- WIRING drain: `community--cult-ui-tabs-illustration-vercel` targets drain
- WIRING description: `community--cult-ui-tabs-illustration-vercel` targets description
- WIRING panel: `community--cult-ui-tabs-illustration-vercel` targets panel
- WIRING words: `community--cult-ui-tabs-illustration-vercel` targets words
- WIRING stream: `community--cult-ui-tabs-illustration-vercel` targets stream
- WIRING caret: `community--cult-ui-tabs-illustration-vercel` targets caret
- WIRING globe: `community--cult-ui-tabs-illustration-vercel` targets globe
- WIRING bar: `community--cult-ui-tabs-illustration-vercel` targets bar
- WIRING clock: `community--cult-ui-tabs-illustration-vercel` targets clock
- WIRING elapsed: `community--cult-ui-tabs-illustration-vercel` targets elapsed
- RULE: features: is a list of { id:, title:, description:, badge: }. The id picks the panel: text (a streamed reply), image (the globe) or video (the colour bars); a feature with another id shows an empty side.
- RULE: active: is the id of the feature shown first (the first feature when blank).
- RULE: title: is the heading and reply: the words the Text panel streams; every word has a locale key under community.cult_ui_tabs_illustration_vercel.
- RULE: The section moves to the next feature every six seconds while motion is on; a press chooses a feature at once. There is no pause control and no option for the interval.
