# community_magicui_client_tweet_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_client_tweet_card (`magicui_client_tweet_card`)

Class: Community::MagicuiClientTweetCard::Component - BEM block `community-magicui_client_tweet_card`.
- `api_url:` (string) - Your own address for the tweet's JSON, in place of X's syndication endpoint.
- `expires_in:` (any) - default 1 hour - How long a fetched tweet stays in Rails.cache.
- `id:` (string) - The tweet's numeric id.
- `lazy:` (boolean) - default false - true renders a tweet the cache lacks as the original's loading skeleton and loads it in a Turbo frame, so the page does not wait on X.
- `logo:` (string) - The mark in the corner, passed to the tweet card: "twitter" (the bird, its default) or "x".
- `play_video:` (boolean) - default true - false shows a video tweet's poster as a photo instead of the video.
- PART `magicui-client-tweet-card` - The tweet card's root (its parts keep the magicui-tweet-card names), or the Tweet not found box
- PART `magicui-client-tweet-card-not-found` - The Tweet not found heading
- PART `magicui-client-tweet-card-frame` - With lazy:, the Turbo frame the tweet loads into (display: contents)
- PART `magicui-client-tweet-card-skeleton` - The original's loading skeleton: an avatar, a line and a block, pulsing
- RULE: Pass id: (the tweet's numeric id); the server fetches the tweet at render time and caches it in Rails.cache for an hour.
- RULE: On any failure it renders Tweet not found in a box as wide as its column, or the block when one is given.
- RULE: api_url: replaces the syndication address with your own JSON endpoint answering the syndication tweet, bare or under "data".
- RULE: lazy: true keeps a cold fetch off the page's render: a skeleton shows and a Turbo frame loads the tweet by asking the page again (a GET of the same address), so the page must answer that GET and load Turbo.
