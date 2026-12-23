# community_astryx_component_syntax_theme - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_syntax_theme (`astryx_component_syntax_theme`)

Class: Community::AstryxComponentSyntaxTheme::Component - BEM block `community-astryx_component_syntax_theme`.
Content block REQUIRED (the code blocks the theme colours) - a blockless call raises.
- `theme:` (any) - default "one_dark_pro" - A preset's name, or { name:, tokens: } with the 14 colours (each a value or a [light, dark] pair) and optional added, removed, added_marker, removed_marker.
- PART `astryx-component-syntax-theme` - The wrapper, display: contents; the theme's <style> block is its first child | states: data-astryx-syntax-theme (the theme's name); data-astryx-component-syntax-theme (the scope its <style> block is written for)
- RULE: theme: is a preset's name (:one_dark_pro, :dracula, :github_light, ...) or { name:, tokens: } with all 14 colour tokens; a colour is one CSS value or a [light, dark] pair.
- RULE: Put poetry_code_block inside it, under the astryx-component-code-block scope class: the colour properties mean nothing without that restyle.
- RULE: A preset paints the block's own background and plain text, so a dark preset stays dark on a light page.
