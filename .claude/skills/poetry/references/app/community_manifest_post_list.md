# community_manifest_post_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_post_list (`manifest_post_list`)

Class: Community::ManifestPostList::Component - BEM block `community-manifest_post_list`.
- `columns:` (integer) - one of 2|3|4, default 2 - Grid and fullwidth columns: 2, 3 or 4.
- `posts:` (any) - default [] - The posts: manifest_post_card post hashes.
- `show_author:` (boolean) - default true - Show the author on each card.
- `show_category:` (boolean) - default true - Show the category on each card.
- `variant:` (symbol) - one of list|grid|carousel|fullwidth, default "list" - list, grid, carousel or fullwidth.
- PART `manifest-post-list` - The root, laid out by variant
- PART `manifest-post-list-track` - The carousel's sliding row of cards
- PART `manifest-post-list-dot` - A carousel dot (a button); data-active on the current slide
- WIRING root: `community--manifest-post-list` registers; values variant; actions reapply on turbo:morph-element
- RULE: Each post is manifest_post_card's post hash: title, excerpt, cover_image, author ({ name:, avatar: }), published_at, read_time, tags, category, url.
- RULE: list shows the first three posts, grid the first four; carousel and fullwidth show them all.
- RULE: columns: is 2, 3 or 4 and applies to grid (4 reads as 3, as in the original) and fullwidth.
