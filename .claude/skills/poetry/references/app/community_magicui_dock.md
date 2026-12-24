# community_magicui_dock - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_dock (`magicui_dock`)

Class: Community::MagicuiDock::Component - BEM block `community-magicui_dock`.
Content block REQUIRED (the items, each a direct child) - a blockless call raises.
- `animate:` (boolean) - default true - Turns the swell off; the dock renders the same at rest.
- `direction:` (symbol) - one of top|middle|bottom, default "middle" - Where items sit on the bar's cross axis: top, middle or bottom.
- `distance:` (integer) - default 140 - How far, in pixels, the swell reaches from the pointer.
- `label:` (string) - The navigation's accessible name.
- `magnification:` (float) - default 1.5 - The scale of the item under the pointer.
- `spring:` (any) - default {"stiffness" => 150, "damping" => 12, "mass" => 0.1} - The items' spring: { stiffness:, damping:, mass: } or a poetry-motion spring token.
- PART `magicui-dock` - The wrapper centering the frosted bar
- RULE: Each direct child is one item: a link or button with an accessible name, about 40px square (size-10). A poetry_separator(orientation: :vertical) between groups is not an item and stays still.
- RULE: Leave room around the dock for the swell: items grow past the bar and the row widens. An item's size is its class; data-dock-magnification on it sets its own scale.
