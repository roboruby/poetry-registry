# community_cult_ui_neumorph_eyebrow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_neumorph_eyebrow (`cult_ui_neumorph_eyebrow`)

Class: Community::CultUiNeumorphEyebrow::Component - BEM block `community-cult_ui_neumorph_eyebrow`.
Content block REQUIRED (the eyebrow's text) - a blockless call raises.
- `intent:` (symbol) - one of default|primary|secondary, default "default", required - The colour: :default (warm grey), :primary (blue) or :secondary (green).
- PART `cult-ui-neumorph-eyebrow` - The pill | states: data-intent=default|primary|secondary (always - intent:)
- RULE: The text is the content block: cult_ui_neumorph_eyebrow(intent: :primary) { "New" }.
- RULE: It is a plain div; centre it in a column with flex flex-col items-center, or let it sit at the start of a block.
