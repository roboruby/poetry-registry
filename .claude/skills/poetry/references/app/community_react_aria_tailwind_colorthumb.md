# community_react_aria_tailwind_colorthumb - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_react_aria_tailwind_colorthumb (`react_aria_tailwind_colorthumb`)

Class: Community::ReactAriaTailwindColorthumb::Component - BEM block `community-react_aria_tailwind_colorthumb`.
- `color:` (string) - default "transparent" - Any CSS colour: the value at the thumb's point.
- `disabled:` (boolean) - default false - Greys the thumb out, as its control does when disabled.
- PART `react-aria-tailwind-colorthumb` - The round handle; holds the control's input
- RULE: color: is any CSS colour: the value under the handle.
- RULE: The composing control positions the thumb and nests its focusable input in the block; do not pass style:, which replaces the colour.
