# community_astryx_component_code - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_code (`astryx_component_code`)

Class: Community::AstryxComponentCode::Component - BEM block `community-astryx_component_code`.
- `color:` (symbol) - one of primary|secondary|inherit, default "primary" - The text colour: primary (the foreground), secondary (the muted foreground) or inherit.
- `size:` (symbol) - one of inherit - Pass inherit to take the surrounding font size and line height; unset is the type scale's 14px.
- PART `astryx-component-code` - The code element | states: data-color=primary|secondary|inherit (always - the colour role); data-size=inherit (set when size: is)
- RULE: The content is the code, as text; it renders a <code> and stays inline.
- RULE: Inside text of another size, pass size: :inherit so the code takes that size and line height.
- RULE: For a block of code on several lines, use Poetry's code block.
