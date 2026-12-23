# community_magicui_tweet_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_tweet_card (`magicui_tweet_card`)

Class: Community::MagicuiTweetCard::Component - BEM block `community-magicui_tweet_card`.
- `avatar_src:` (string) - The author's profile picture URL.
- `card_image:` (string) - A link card's thumbnail, shown when there are no photos or video.
- `logo:` (string) - one of twitter|x, default "twitter" - The mark in the corner that links to the tweet: "twitter" (the bird) or "x".
- `name:` (string) - The author's display name.
- `photos:` (any) - default [] - The tweet's photos: an array of { url:, width:, height: } hashes.
- `screen_name:` (string) - The author's handle, without the @.
- `text:` (string) - The tweet's text, plain; entities are linked on render.
- `url:` (string) - The tweet's address; defaults to the author's profile.
- `verified:` (boolean) - default false - Shows the verified badge after the name.
- `video:` (any) - The tweet's video: a { src:, poster: } hash.
- PART `magicui-tweet-card` - The bordered card | states: data-not-found (there is no tweet: the plain not-found box)
- PART `magicui-tweet-card-header` - Avatar, name, handle and the logo that links to the tweet
- PART `magicui-tweet-card-body` - The tweet's text
- PART `magicui-tweet-card-media` - Photos, video or the link card image
- PART `magicui-tweet-card-not-found` - Shown when there is no tweet
- RULE: Pass the tweet's data (name:, screen_name:, avatar_src:, text:, url:); the card fetches nothing. Without name: and text: it renders Tweet not found.
- RULE: text: is plain text: URLs, @mentions, #hashtags and $cashtags become links to x.com; strip the trailing t.co media link before passing it.
- RULE: photos: is an array of { url:, width:, height: }; video: is { src:, poster: } with an mp4 src; card_image: is a link card's thumbnail URL, shown only without photos or video.
