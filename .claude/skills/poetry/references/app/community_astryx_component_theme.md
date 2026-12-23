# community_astryx_component_theme - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_theme (`astryx_component_theme`)

Class: Community::AstryxComponentTheme::Component - BEM block `community-astryx_component_theme`.
Content block REQUIRED (the subtree the theme applies to) - a blockless call raises.
- `mode:` (symbol) - one of system|light|dark, default "system" - system follows the page; dark makes the subtree dark; light gives it a light color-scheme.
- `tokens:` (any) - default {} - The theme: the original's token names to a value or a [light, dark] pair.
- PART `astryx-component-theme` - The wrapper, display: contents; the theme's <style> block is its first child | states: data-astryx-component-theme (set when the theme writes a token: the name its <style> block is scoped to)
- RULE: tokens: is keyed by the original's token names ("--color-accent"); a value is one CSS value or a [light, dark] pair of colours.
- RULE: Compose Poetry's components inside: they read the theme's tokens. Keep a theme as a frozen hash constant and pass it wherever it applies.
- RULE: mode: :dark makes the subtree dark whatever the page is; :system (the default) follows the page.
