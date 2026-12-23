# community_supabase_realtime_flow_nextjs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_supabase_realtime_flow_nextjs (`supabase_realtime_flow_nextjs`)

Class: Community::SupabaseRealtimeFlowNextjs::Component - BEM block `community-supabase_realtime_flow_nextjs`.
- `edges:` (any) - default [] - The edges: { id:, source:, target: } hashes, with optional animated: and label:. With a document, its first seed.
- `expires_in:` (any) - How long the grant lasts (10.minutes); yrby's default is a month.
- `field:` (string) - The record's collaborative document, as has_collaborative_document names it (:diagram).
- `height:` (any) - default 550 - The canvas height: pixels, or any CSS length.
- `label:` (string) - The diagram's accessible name; "Flow diagram" when blank.
- `nodes:` (any) - default [] - The nodes: { id:, label:, x:, y: } hashes, with optional type: (default, input or output) and width:. With a document, its first seed.
- `record:` (any) - The record whose document this is; its model declares has_collaborative_document.
- `refresh:` (string) - A same-origin URL answering { grant: } for this document, fetched when a grant is rejected.
- PART `supabase-realtime-flow-nextjs` - The canvas root, at the given height | states: data-collaborative
- PART `supabase-realtime-flow-nextjs-pane` - The shell's dotted background, until the diagram is up
- PART `supabase-realtime-flow-nextjs-viewport` - The shell's layer holding the edges and nodes, fitted to the height
- PART `supabase-realtime-flow-nextjs-edge` - One edge of the shell: its curve | states: data-animated
- PART `supabase-realtime-flow-nextjs-node` - One node of the shell
- PART `supabase-realtime-flow-nextjs-handle` - A node's connection point, top (target) or bottom (source)
- PART `supabase-realtime-flow-nextjs-controls` - The shell's zoom, fit and lock buttons, inert until the diagram is up
- PART `supabase-realtime-flow-nextjs-overlay` - The syncing or error message over a shared diagram's canvas
- RULE: nodes: are { id:, label:, x:, y: } hashes (type: input has no target handle, output no source handle); edges: are { id:, source:, target: } with optional animated: and label:.
- RULE: record: and field: grant write access to the record's document: render it only on pages where the user may edit the record.
- RULE: Without record: and field:, or without yrby in the host, it is a local diagram; listen for community--supabase-realtime-flow-nextjs:change to save it.
