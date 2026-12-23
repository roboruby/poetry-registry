# community_assistant_ui_elements_flow_graph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_flow_graph (`assistant_ui_elements_flow_graph`)

Class: Community::AssistantUiElementsFlowGraph::Component - BEM block `community-assistant_ui_elements_flow_graph`.
- `edges:` (any) - default [] - Links: an array of { from:, to: } hashes naming node ids.
- `nodes:` (any) - default [] - Steps: an array of { id:, label:, column:, row:, state: } hashes.
- `visible_count:` (integer) - default 0 - How many nodes, from the first, are drawn.
- PART `assistant-ui-elements-flow-graph` - The card holding the graph; it scrolls sideways when the graph is wider
- PART `assistant-ui-elements-flow-graph-canvas` - The sized box the nodes and edges are positioned in
- PART `assistant-ui-elements-flow-graph-edges` - The SVG under the nodes
- PART `assistant-ui-elements-flow-graph-edge` - One curve between two nodes | states: data-live=true|false (always)
- PART `assistant-ui-elements-flow-graph-node` - One step | states: data-state=done|active|pending (always)
- PART `assistant-ui-elements-flow-graph-label` - A step's label
- RULE: nodes: is an array of { id:, label:, column:, row:, state: } with state "done", "active" or "pending"; edges: is an array of { from:, to: } by node id.
- RULE: visible_count: is how many nodes, in order, are drawn so far; re-render with a larger one as the work goes on.
