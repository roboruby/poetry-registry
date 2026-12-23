# community_magicui_light_rays - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_light_rays (`magicui_light_rays`)

Class: Community::MagicuiLightRays::Component - BEM block `community-magicui_light_rays`.
- `blur:` (integer) - default 36 - Blur radius of each ray, in px.
- `color:` (string) - default "color-mix(in oklab, var(--chart-1) 20%, transparent)" - Any CSS color; its alpha sets the strength.
- `count:` (integer) - default 7 - How many rays.
- `length:` (string) - default "70vh" - Height of each ray, any CSS length.
- `seed:` (integer) - default 7 - Picks the arrangement of rays.
- `speed:` (integer) - default 14 - Seconds per fade cycle.
- PART `magicui-light-rays` - The absolute, clipped, non-interactive root
- PART `magicui-light-rays-glow` - A faint radial glow behind the rays
- PART `magicui-light-rays-ray` - One swaying beam
- RULE: A background effect: put it first inside a relative container and layer the content above it.
- RULE: color: takes any CSS color, its alpha sets the strength; speed: is seconds per cycle; seed: reshuffles the rays.
