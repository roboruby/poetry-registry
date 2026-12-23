# community_cult_ui_fluid_ai_workloads - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_fluid_ai_workloads (`cult_ui_fluid_ai_workloads`)

Class: Community::CultUiFluidAiWorkloads::Component - BEM block `community-cult_ui_fluid_ai_workloads`.
- `background_color:` (string) - default "var(--background)" - The ground behind the drawing.
- `bubble_fill:` (string) - default "var(--muted)" - The fill of the chat bubbles.
- `bubble_stroke:` (string) - default "var(--border)" - The outline of the chat bubbles.
- `card_fill:` (string) - default "var(--card)" - The fill of every card.
- `card_stroke:` (string) - default "var(--border)" - The outline of every card.
- `connector_dot_fill:` (string) - default "var(--card)" - The fill of the dots where lines meet the right cards.
- `connector_dot_stroke:` (string) - default "var(--border)" - The outline of those dots.
- `connector_line_color:` (string) - default "var(--muted-foreground)" - The short line from the chat card to the centre card.
- `height:` (integer) - default 195 - The SVG's height in pixels.
- `label:` (string) - default "Fluid AI workloads illustration" - The accessible name.
- `line_color_bottom:` (string) - default "#45DEC4" - The bottom branch line.
- `line_color_lower_mid:` (string) - default "#FFB224" - The lower middle branch line.
- `line_color_top:` (string) - default "#52AEFF" - The top branch line.
- `line_color_upper_mid:` (string) - default "#E5484D" - The upper middle branch line.
- `logo_color:` (string) - default "var(--foreground)" - The centre mark and the three window dots.
- `width:` (integer) - default 448 - The SVG's width in pixels.
- PART `cult-ui-fluid-ai-workloads` - The SVG root
- RULE: width: and height: size the SVG in pixels; its drawing scales to fit and keeps its proportions.
- RULE: Every colour option takes any CSS colour, a theme token such as var(--card) included.
- RULE: label: names the illustration for assistive technology.
