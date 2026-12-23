# community_manifest_post_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_post_card (`manifest_post_card`)

Class: Community::ManifestPostCard::Component - BEM block `community-manifest_post_card`.
- `post:` (any) - default {} - The post: { title:, excerpt:, cover_image:, author: { name:, avatar: }, published_at:, read_time:, tags:, category:, url: }.
- `show_author:` (boolean) - default true - Show the author and date.
- `show_category:` (boolean) - default true - Show the category label.
- `show_image:` (boolean) - default true - Show the cover image (the covered layout always shows it).
- `variant:` (symbol) - one of default|compact|horizontal|covered, default "default" - The layout: default, compact, horizontal or covered.
- PART `manifest-post-card` - The card
- RULE: post: is a hash with title, excerpt, cover_image, author ({ name:, avatar: }), published_at, read_time, tags, category and url; every key is optional.
- RULE: variant: picks the layout (:default, :compact, :horizontal, :covered); show_image:, show_author: and show_category: hide those parts.
- RULE: The button is a link to post[:url]; without a url it renders as a plain button for the host to wire.
