# community_cult_ui_squiggle_arrow - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_squiggle_arrow (`cult_ui_squiggle_arrow`)

Class: Community::CultUiSquiggleArrow::Component - BEM block `community-cult_ui_squiggle_arrow`.
- `direction:` (symbol) - one of right|left|down|up, default "right" - Which way the arrow points.
- `variant:` (symbol) - one of wavy|bouncy|smooth, default "wavy" - The line's style: wavy, bouncy or smooth.
- `height:` (float) - default 100 - The SVG's height attribute, in pixels.
- `label:` (string) - default "Squiggly arrow" - The title that names the arrow for assistive technology.
- `stroke_width:` (float) - default 2.5 - The stroke width, in viewBox units.
- `width:` (float) - default 200 - The SVG's width attribute, in pixels.
- PART `cult-ui-squiggle-arrow` - The SVG
- RULE: variant: is :wavy, :bouncy or :smooth; direction: is :right, :left, :down or :up.
- RULE: width:, height: and stroke_width: are numbers written as SVG attributes (200, 100 and 2.5 by default); the SVG is max-w-full so it shrinks inside a narrow container.
- RULE: The arrow draws in currentColor: pass a text colour class (class: "text-primary") to recolour it.
