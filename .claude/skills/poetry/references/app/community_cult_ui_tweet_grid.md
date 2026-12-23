# community_cult_ui_tweet_grid - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_tweet_grid (`cult_ui_tweet_grid`)

Class: Community::CultUiTweetGrid::Component - BEM block `community-cult_ui_tweet_grid`.
- `columns:` (integer) - one of 1|2|3|4|5, default 3 - How many columns at the widest: 1 to 5, each stepping in at its own breakpoint.
- `spacing:` (symbol) - one of sm|md|lg, default "md" - The gap under each card: :sm, :md or :lg.
- `tweets:` (any) - default [] - The tweet ids, one placeholder card each, in reading order down the columns.
- PART `cult-ui-tweet-grid` - The grid; class: and other attributes land here | states: data-columns=1|2|3|4|5 (always - the column count)
- PART `cult-ui-tweet-grid-item` - One card's cell, kept whole inside its column
- PART `cult-ui-tweet-grid-card` - The placeholder card
- PART `cult-ui-tweet-grid-avatar` - The round avatar with its initial
- RULE: The cards are placeholders that print the tweet id; the component never loads a tweet.
