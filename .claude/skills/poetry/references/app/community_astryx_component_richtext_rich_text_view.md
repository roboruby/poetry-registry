# community_astryx_component_richtext_rich_text_view - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_richtext_rich_text_view (`astryx_component_richtext_rich_text_view`)

Class: Community::AstryxComponentRichtextRichTextView::Component - BEM block `community-astryx_component_richtext_rich_text_view`.
- `error_fallback:` (string) - Text shown instead when value does not parse. A block takes its place; with neither, nothing shows.
- `value:` (any) - The document: Lexical's serialized editor state, as a JSON String or a Hash.
- PART `astryx-component-richtext-rich-text-view` - The document's root: a block wearing the editor's document class, with no role.
- RULE: value: is the editor's serialized state (a JSON String or a Hash), the same value astryx_component_richtext_rich_text_editor posts.
- RULE: It is content, not a field: give it a heading or label of your own where one is needed.
- RULE: An unreadable value draws nothing unless error_fallback: or a block is given.
