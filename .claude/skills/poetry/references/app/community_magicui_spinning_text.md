# community_magicui_spinning_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_spinning_text (`magicui_spinning_text`)

Class: Community::MagicuiSpinningText::Component - BEM block `community-magicui_spinning_text`.
- `duration:` (integer) - default 10 - Seconds per full turn.
- `radius:` (integer) - default 5 - Distance of the letters from the centre, in ch units.
- `reverse:` (boolean) - default false - Turn counter-clockwise.
- `text:` (string) - The text set around the circle.
- PART `magicui-spinning-text` - The turning ring
- PART `magicui-spinning-text-letter` - One letter, placed on the circle
- RULE: text: is one string; a trailing space is added so the ring closes. Put a separator like a bullet at the end for a clean seam.
- RULE: The ring has no size of its own: give it a width and height with class:, and the radius in ch units sets how far the letters sit from the centre.
