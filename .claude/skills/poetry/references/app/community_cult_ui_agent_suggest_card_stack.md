# community_cult_ui_agent_suggest_card_stack - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_agent_suggest_card_stack (`cult_ui_agent_suggest_card_stack`)

Class: Community::CultUiAgentSuggestCardStack::Component - BEM block `community-cult_ui_agent_suggest_card_stack`.
- `background_color:` (string) - default "transparent" - The fill behind both cards.
- `badge_color:` (string) - default "#388e4a" - The back card's badge.
- `badge_text_color:` (string) - default "var(--primary-foreground)" - The badge's text.
- `border_color:` (string) - Replaces card_stroke when given.
- `bot_badge_color:` (string) - default "var(--muted)" - The disc behind the eye icon.
- `bot_badge_stroke_color:` (string) - default "var(--border)" - The bot badges' outline.
- `bot_badge_text_color:` (string) - default "var(--muted-foreground)" - The bot badges' text.
- `card_fill:` (string) - default "var(--card)" - The cards' fill.
- `card_stroke:` (string) - default "var(--border)" - The cards' outline.
- `commit_button_fill:` (string) - default "var(--muted)" - The commit button's fill.
- `commit_button_stroke:` (string) - default "var(--border)" - The commit button's outline.
- `commit_button_text:` (string) - default "Commit to main" - The commit button's label.
- `commit_button_text_color:` (string) - default "var(--foreground)" - The commit button's text.
- `error_color:` (string) - default "color-mix(in oklab, #c63d3d 50%, var(--muted))" - The error part of a bar.
- `eye_icon_color:` (string) - default "var(--muted-foreground)" - The eye icon.
- `header_badge:` (string) - default "Open" - The badge on the back card.
- `header_title:` (string) - default "Adding a #5347" - The title on the back card.
- `height:` (integer) - default 178 - The drawing's height in pixels.
- `mixed_progress_separator_color:` (string) - default "color-mix(in oklab, var(--foreground) 12%, transparent)" - The line between the halves of a mixed bar.
- `muted_text_color:` (string) - default "var(--muted-foreground)" - The number on the back card.
- `progress_bar_background:` (string) - default "color-mix(in oklab, var(--muted) 85%, #388e4a 15%)" - The bars' track.
- `progress_bar_stroke_color:` (string) - default "var(--border)" - The bars' outline.
- `success_color:` (string) - default "color-mix(in oklab, #388e4a 50%, var(--muted))" - The success part of a bar.
- `suggestions:` (any) - default [{"title" => "Vercel", "progress" => 8, "status" => "success"}, {"title" => "Vercel", "progress" => 8, "status" => "mixed", "mixed_progress" => {"success" => 92, "error" => 8}}] - Two rows as {title:, progress:, status:, mixed_progress:} hashes; progress is 0 to 100.
- `text_color:` (string) - default "var(--foreground)" - Titles and the default logo.
- `width:` (integer) - default 444 - The drawing's width in pixels; it still shrinks to fit its container.
- PART `cult-ui-agent-suggest-card-stack` - The SVG drawing, a labelled image
- PART `cult-ui-agent-suggest-card-stack-header-card` - The back card with the badge, title and number
- PART `cult-ui-agent-suggest-card-stack-main-card` - The front card holding both rows and the button
- PART `cult-ui-agent-suggest-card-stack-row-primary` - The first suggestion's logo, title and bot badge
- PART `cult-ui-agent-suggest-card-stack-progress-primary` - The first suggestion's bar
- PART `cult-ui-agent-suggest-card-stack-row-secondary` - The second suggestion's logo, title, bot badge and time
- PART `cult-ui-agent-suggest-card-stack-progress-secondary` - The second suggestion's bar, green, red or mixed
- PART `cult-ui-agent-suggest-card-stack-commit-button` - The commit button drawn at the card's foot
- RULE: suggestions: is an array of {title:, progress:, status:, mixed_progress:} hashes; only the first two are drawn.
- RULE: status: is success, error or mixed; the first row is always drawn green, and a mixed row reads mixed_progress: {success:, error:}.
- RULE: Colour options take any CSS colour, including var(--token) and color-mix(); the defaults follow the theme.
- RULE: The logo is the content block, as SVG markup at 16 by 16 units; with none the item draws its own glyph.
