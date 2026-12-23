# community_neobrutalism_s38 - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_neobrutalism_s38 (`neobrutalism_s38`)

Class: Community::NeobrutalismS38::Component - BEM block `community-neobrutalism_s38`.
- `color:` (string) - default "currentColor" - The shape's fill: any CSS colour or var().
- `height:` (any) - The svg's height attribute when size: is not given.
- `label:` (string) - The accessible name. Given, the star is an image with this name; else it is hidden.
- `path_class:` (string) - Classes on the path (stroke-3, stroke-foreground, ...).
- `size:` (any) - The svg's width and height in px; wins over width: and height:.
- `stroke:` (string) - The outline's colour: any CSS colour or var(). No outline when unset.
- `stroke_width:` (any) - The outline's width in viewBox units: 2 is 2px when the star is 200px.
- `width:` (any) - The svg's width attribute when size: is not given.
- PART `neobrutalism-s38` - The svg, which takes class: and any other html attribute
- PART `neobrutalism-s38-path` - The shape, which takes color:, stroke:, stroke_width: and path_class:
- RULE: color: and stroke: are written into the path's fill and stroke attributes, so any CSS colour or var() works; leave color: unset to paint the star in the text colour (a text-* class).
- RULE: size: sets width and height in px and wins over width: and height:; with none of the three, size the svg with classes (size-12, or w-full h-full inside a sized box).
- RULE: It is hidden from assistive technology; pass label: when the star says something on its own.
