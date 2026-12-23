# community_cult_ui_illustration_globe_vercel - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_illustration_globe_vercel (`cult_ui_illustration_globe_vercel`)

Class: Community::CultUiIllustrationGlobeVercel::Component - BEM block `community-cult_ui_illustration_globe_vercel`.
- `accent_color:` (string) - default "#45DEC4" - The arcs' and pulses' colour: any CSS colour, a theme token included.
- `duration:` (float) - default 4.5 - Seconds one run of the arcs and pulses takes; it repeats.
- `label:` (string) - The figure's accessible name (default: Deployment globe).
- `nodes:` (any) - default [{"id" => "n1", "trajectory" => [[3, 0], [3, 1], [3, 2], [3, 3]]}, {"id" => "n2", "trajectory" => [[-3, 0], [-3, 1], [-3, 2], [-3, 3], [-3, 4]]}, {"id" => "n3", "trajectory" => [[1, 0], [1, 1], [1, 2]]}, {"id" => "n4", "trajectory" => [[-1, 0], [-1, 1], [-2, 1]]}, {"id" => "n5", "trajectory" => [[0, 0], [0, 1], [0, 2], [0, 3], [-1, 3]]}, {"id" => "n6", "trajectory" => [[2, 0], [2, 1]]}] - The nodes: { id:, trajectory: [[meridian, row], ...], icon: }.
- `replay_label:` (string) - The replay button's name (default: Replay globe animation).
- `status:` (symbol) - default "deployed" - The deploy's state: :deploying, :deployed or :error.
- `status_labels:` (any) - The badge's words by status, { deploying:, deployed:, error: } (default: deploying…, deployed, failed).
- PART `cult-ui-illustration-globe-vercel` - The figure: the globe and the badge under it | states: data-status=deploying|deployed|error (the deploy's state)
- PART `cult-ui-illustration-globe-vercel-svg` - The globe's SVG, 800 by 400, drawing its lower half below its box
- PART `cult-ui-illustration-globe-vercel-wireframe` - The circle, meridians and latitude lines, at 0.75 opacity
- PART `cult-ui-illustration-globe-vercel-accent` - What takes the accent colour (as color): the arcs and the nodes
- PART `cult-ui-illustration-globe-vercel-paths` - Every node's arc, hidden while the deploy has failed
- PART `cult-ui-illustration-globe-vercel-path` - One node's arc and the moving gradient that lights it
- PART `cult-ui-illustration-globe-vercel-node-marker` - One node: its pulse ring, its face and its icon
- PART `cult-ui-illustration-globe-vercel-pulse` - The ring that grows from a node as its arc arrives
- PART `cult-ui-illustration-globe-vercel-face` - A node's disc, in the background colour with a border ring
- PART `cult-ui-illustration-globe-vercel-icon` - A node's icon, or the dot it shows without one
- PART `cult-ui-illustration-globe-vercel-status` - The badge under the globe
- PART `cult-ui-illustration-globe-vercel-word` - The status word
- PART `cult-ui-illustration-globe-vercel-replay` - The button that runs the animation again
- WIRING root: `community--cult-ui-illustration-globe-vercel` registers; values status (if tunable?), accent_color (if tunable?), labels (if tunable?), icons (if tunable?), icon_paths (if tunable?)
- WIRING svg: `community--cult-ui-illustration-globe-vercel` targets svg
- WIRING accent: `community--cult-ui-illustration-globe-vercel` targets accent
- WIRING node_marker: `community--cult-ui-illustration-globe-vercel` targets marker
- WIRING word: `community--cult-ui-illustration-globe-vercel` targets word
- WIRING replay: `community--cult-ui-illustration-globe-vercel` actions replay on click
- RULE: status: is :deploying, :deployed or :error; :error drops the arcs and draws the pulses in the destructive colour.
- RULE: nodes: is a list of { id:, trajectory:, icon: }. A trajectory is [[meridian, row], ...]: meridians run from -4 (left edge) to 4 (right edge) with 0 in the middle, rows from 0 (the north pole) to 5 (the equator, the base of the box). The arc runs from the pole along those steps; the node sits at the last.
- RULE: icon: is a built-in name (triangle, server, database, globe, shield, zap, cloud, hexagon) or { d:, view_box: } for any SVG path; a node without one is a dot.
- RULE: The globe draws its lower half below its box, as the original does: put it above a fade or in a box that clips it.
- RULE: With an id:, a button with data-cult-ui-illustration-globe-vercel-for: the id, data-cult-ui-illustration-globe-vercel-option: status, accent_color or icons, and the setting as its value changes the globe at once; icons takes a JSON list, one entry per node.
