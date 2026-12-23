# community_cult_ui_dynamic_island - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_dynamic_island (`cult_ui_dynamic_island`)

Class: Community::CultUiDynamicIsland::Component - BEM block `community-cult_ui_dynamic_island`.
- `cycle:` (any) - The sizes a --cycle command steps through, in order; the states' sizes when blank.
- `queue:` (any) - default [] - Steps played on load: [size, delay in ms] pairs or { size:, delay: } hashes, each delay after the step before.
- `size:` (symbol) - default "default" - The island's size at first; with queue:, the size the queue starts from.
Slots: states (The content for one size (size:), the block its markup; class: and other attributes go on its box, which fills the island.; many; with_state yields NOTHING to the block - no |param|, write content directly), fallback (The content for every size without a state; class: and other attributes go on its box.; with_fallback yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-dynamic-island` - The box that centres the island; the controller rides here | states: data-size=reset|empty|default|compact|compactLong|large|long|minimalLeading|minimalTrailing|compactMedium|medium|tall|ultra|massive (always - the island's size); data-previous=reset|empty|default|compact|compactLong|large|long|minimalLeading|minimalTrailing|compactMedium|medium|tall|ultra|massive (always - the size before it); data-same (the size equals the one before (the parts rest hidden, as in the original)); data-instant (for one frame on load, while the island starts from nothing)
- PART `cult-ui-dynamic-island-island` - The black pill, sized by the root's data-size; tokens inside resolve dark
- PART `cult-ui-dynamic-island-state` - One size's content, hidden unless the island is at its size | states: data-entering (container or parts: the entrance it plays, set by the controller)
- PART `cult-ui-dynamic-island-fallback` - The content for sizes without a state
- PART `cult-ui-dynamic-island-title` - A title that grows from nothing and fades in when its size comes
- PART `cult-ui-dynamic-island-description` - A description that grows from nothing and fades in
- PART `cult-ui-dynamic-island-div` - A box that grows from 0.9 and fades in
- WIRING root: `community--cult-ui-dynamic-island` registers; values size, previous, start (if), queue (if), cycle; actions command on command
- WIRING island: `community--cult-ui-dynamic-island` targets island
- WIRING state: `community--cult-ui-dynamic-island` targets state
- WIRING fallback: `community--cult-ui-dynamic-island` targets fallback
- RULE: size: and every size in queue:, cycle: and with_state(size:) is one of the original's presets: reset, empty, default, compact, compactLong (or :compact_long), large, long, minimalLeading, minimalTrailing, compactMedium, medium, tall, ultra, massive.
- RULE: The island is black in every scheme and its content renders as on a dark surface: give text white or light colours (text-white), and theme tokens inside resolve to their dark values.
- RULE: queue: is [[size, delay_ms], ...] or [{ size:, delay: }, ...]; the server renders its last step, and the page plays it from size: on load with motion on.
- RULE: Wrap content that should enter on a change in island.dynamic_title, island.dynamic_description or island.dynamic_div inside a with_state block; anything else appears at once.
