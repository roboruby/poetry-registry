# community_astryx_component_blockquote - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_blockquote (`astryx_component_blockquote`)

Class: Community::AstryxComponentBlockquote::Component - BEM block `community-astryx_component_blockquote`.
Content block REQUIRED (the quoted text) - a blockless call raises.
- `cite:` (string) - The source of the quotation, shown after it in a cite element. Blank shows none.
- PART `astryx-component-blockquote` - The blockquote element: the rule, the padding and the secondary text colour
- RULE: Use it for quoted text, testimonials and excerpts from a source; a callout or note is a banner or alert instead.
- RULE: Pass the source as cite:, a string, not as your own footer inside the content.
- RULE: The look is in the base layer: a class: on it (a margin, a width) wins.
