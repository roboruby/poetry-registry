# community_magicui_animated_theme_toggler - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_animated_theme_toggler (`magicui_animated_theme_toggler`)

Class: Community::MagicuiAnimatedThemeToggler::Component - BEM block `community-magicui_animated_theme_toggler`.
- `duration:` (integer) - default 400 - The reveal's length in milliseconds.
- `from_center:` (boolean) - default false - Grows the reveal from the viewport centre instead of the button.
- `shape:` (symbol) - one of circle|square|triangle|diamond|hexagon|rectangle|star, default "circle" - The reveal's outline: circle, square, triangle, diamond, hexagon, rectangle or star.
- PART `magicui-animated-theme-toggler` - The Button itself - the controller rides here
- PART `magicui-animated-theme-toggler-moon` - The moon, shown in light mode
- PART `magicui-animated-theme-toggler-sun` - The sun, shown in dark mode
- WIRING root: `community--magicui-animated-theme-toggler` registers; values shape, duration, from_center; actions toggle on click
- RULE: The page's dark mode is the .dark class on <html>; render poetry_color_scheme_script in the layout head so the choice survives a reload.
- RULE: shape: is the reveal's outline; from_center: true grows it from the viewport centre instead of the button.
