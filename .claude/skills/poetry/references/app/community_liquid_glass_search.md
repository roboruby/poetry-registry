# community_liquid_glass_search - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_search (`liquid_glass_search`)

Class: Community::LiquidGlassSearch::Component - BEM block `community-liquid_glass_search`.
- `arrive:` (boolean) - default false - The field comes in a little large, out of a blur, as it renders: for a field that is summoned.
- `blur:` (float) - default 3.5 - How much the backdrop is frosted, in px like CSS blur().
- `default_layer:` (string) - The layer (its value) the field looks in alone at first; nil: every layer.
- `empty:` (string) - default "No results" - Shown when nothing matches, in the page's language.
- `label:` (string) - required - The field's accessible name.
- `layers:` (any) - required - The layers, in order: { value:, label:, icon: (a Lucide name), items: [{ value:, label:, description:, keywords:, icon:, disabled: }] } or url: for one the server answers (fetched with q, answering a JSON array of the same items).
- `layers_after:` (integer) - default 2000 - How long the empty field waits, under focus or the pointer, before its layers bud off, in ms.
- `limit:` (integer) - default 50 - The most rows listed at once.
- `optics:` (any) - Fine tuning, the original's GlassOptics with snake_case keys, merged over the field's own.
- `placeholder:` (string) - Shown while the field is empty; one too long for it flows through it.
- `tempo:` (symbol) - one of default|quick - :quick grows the field into its results in 250 ms and shuts it in 200; :default the speed it was made with. nil: the page's tempo.
- `tint:` (float) - default 0.74 - How much tint covers the backdrop, 0 to 1.
- PART `liquid-glass-search` - The field's wrapper, 48 px tall; Poetry's command controller rides here | states: data-state=open|closed (always - open while the field shows its results); data-chosen (while one layer is looked in alone); data-apart (while the droplets are out (controller-written)); data-drops (how many droplets fit the field (controller-written)); data-leaving (while the glass shuts over the last rows (controller-written)); data-tempo=default|quick (the tempo, the field's own or the page's); data-arrive (arrive: - the field comes in as it renders)
- PART `liquid-glass-search-field` - The glass: the core's host, growing down over what lies below
- PART `liquid-glass-search-clip` - What cuts the rows at the glass's edge
- PART `liquid-glass-search-row` - The field's own line: lens, chosen layer, text and best match's icon
- PART `liquid-glass-search-lens` - The lens at the start of the field
- PART `liquid-glass-search-chosen` - The chosen layer's chip in the field; a press lets it go
- PART `liquid-glass-search-room` - The text's room, over which the placeholder and completion are drawn
- PART `liquid-glass-search-placeholder` - The placeholder, drawn by the field; it flows when it does not fit
- PART `liquid-glass-search-sizer` - The placeholder measured
- PART `liquid-glass-search-still` - The placeholder at rest
- PART `liquid-glass-search-flow` - The flowing placeholder: two copies, sliding by one
- PART `liquid-glass-search-completion` - The best match's rest after the text, and its layer
- PART `liquid-glass-search-typed` - What was typed, unseen, to place the completion
- PART `liquid-glass-search-rest` - The completion
- PART `liquid-glass-search-origin` - The completion's layer
- PART `liquid-glass-search-best` - The best match's icon at the field's end
- PART `liquid-glass-search-body` - What the field grows down into
- PART `liquid-glass-search-separator` - The hairline under the field's line
- PART `liquid-glass-search-chips` - The layers that answered, as chips
- PART `liquid-glass-search-chip` - One layer's chip; a press looks in it alone
- PART `liquid-glass-search-list` - The rows: Poetry's command list, role listbox
- PART `liquid-glass-search-empty` - Shown when nothing matches, a disabled option
- PART `liquid-glass-search-leaving` - The last rows, a picture, while the glass shuts over them
- PART `liquid-glass-search-drop` - One layer's droplet at the field's end; a press looks in it alone
- PART `liquid-glass-search-drop-icon` - The droplet's icon, which comes in as it lands
- PART `liquid-glass-search-icon` - A row's icon
- PART `liquid-glass-search-text` - A row's label (Poetry's command item text) over its description
- PART `liquid-glass-search-description` - A row's quieter second line
- PART `liquid-glass-search-source` - A row's layer, while every layer is looked in
- PART `liquid-glass-search-layer-template` - A layer: its value, label and url, and its blank row
- PART `liquid-glass-search-item-template` - A known item's row, cloned when it is listed
- WIRING root: `poetry--core--command` registers; values filter | `community--liquid-glass-search` registers; values layers_after, limit, layer (if default_layer?), tempo (if tempo?); actions chose on poetry:command:select, filtered on poetry:command:filter, focused on focusin, blurred on focusout, entered on pointerenter, left on pointerleave, morphed on turbo:morph-element
- WIRING field: `community--liquid-glass-search` actions press on pointerdown; targets field
- WIRING input: `community--liquid-glass-search` actions typed on input, key on keydown; targets input | `poetry--core--command` actions filterInput on input, keydown on keydown
- WIRING item: `poetry--core--command` actions activate on click, pointerHighlight on pointermove
- WIRING chosen: `community--liquid-glass-search` actions release on click; targets chosen
- WIRING chip: `community--liquid-glass-search` actions pick on click; targets chip
- WIRING drop: `community--liquid-glass-search` actions pick on click; targets drop
- WIRING clip: `community--liquid-glass-search` targets clip
- WIRING room: `community--liquid-glass-search` targets room
- WIRING placeholder: `community--liquid-glass-search` targets placeholder
- WIRING sizer: `community--liquid-glass-search` targets sizer
- WIRING still: `community--liquid-glass-search` targets still
- WIRING flow: `community--liquid-glass-search` targets flow
- WIRING completion: `community--liquid-glass-search` targets completion
- WIRING typed: `community--liquid-glass-search` targets typed
- WIRING rest: `community--liquid-glass-search` targets rest
- WIRING origin: `community--liquid-glass-search` targets origin
- WIRING best: `community--liquid-glass-search` targets best
- WIRING body: `community--liquid-glass-search` targets body
- WIRING separator: `community--liquid-glass-search` targets separator
- WIRING chips: `community--liquid-glass-search` targets chips
- WIRING list: `community--liquid-glass-search` targets list
- WIRING empty: `community--liquid-glass-search` targets empty
- WIRING leaving: `community--liquid-glass-search` targets leaving
- WIRING layer_template: `community--liquid-glass-search` targets layerTemplate
- WIRING item_template: `community--liquid-glass-search` targets itemTemplate
- RULE: layers: is the data: each layer { value:, label:, icon: (a Lucide name), items: [...] } or url: for one the server answers with a JSON array of { value, label, description, keywords, disabled }.
- RULE: Act on a chosen row by listening for community--liquid-glass-search:action (detail value, label, layer).
- RULE: class: sizes the field (w-80 unless a w-* is given); it is always 48 px tall at rest and opens downwards over what lies below it.
- RULE: It is clear glass: put it over something to bend (a picture, colour, a grid), not on a flat card.
