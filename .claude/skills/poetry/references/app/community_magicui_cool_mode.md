# community_magicui_cool_mode - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_cool_mode (`magicui_cool_mode`)

Class: Community::MagicuiCoolMode::Component - BEM block `community-magicui_cool_mode`.
- `particle:` (string) - default "circle" - circle, an emoji or short text, or an image URL (http, https or starting with /).
- `size:` (integer) - Particle size in pixels; random among 15, 20, 25, 35 and 45 when unset.
- `speed_horz:` (float) - Sideways speed; random up to 10 when unset.
- `speed_up:` (float) - Upward speed; random up to 25 when unset.
- PART `magicui-cool-mode` - The wrapper span around the content
- WIRING root: `community--magicui-cool-mode` registers; values particle, size, speed_horz, speed_up
- RULE: Wrap one control or a short piece of content; the effect runs while the pointer is held down on it.
- RULE: particle: is "circle", an emoji or short text, or an image URL (http, https or a path starting with /). The effect does not run under reduced motion.
