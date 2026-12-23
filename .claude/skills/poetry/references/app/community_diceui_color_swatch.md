# community_diceui_color_swatch - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_diceui_color_swatch (`diceui_color_swatch`)

Class: Community::DiceuiColorSwatch::Component - BEM block `community-diceui_color_swatch`.
- `size:` (symbol) - one of default|sm|lg, default "default", required
- `color:` (string) - The CSS color shown; none shows an empty swatch.
- `disabled:` (boolean) - default false - Dims the swatch and ignores the pointer.
- `without_transparency:` (boolean) - default false - Shows a translucent color flat, without the checkerboard.
- PART `diceui-color-swatch` - The swatch itself, an image of the color | states: data-disabled (when disabled); data-size=default|sm|lg (always)
- RULE: color: is any CSS color; a swatch with none is empty and named "No color selected".
- RULE: A swatch is an image of a color, named for screen readers; put the color's name or value in visible text beside it when it matters.
