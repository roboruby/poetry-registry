# community_assistant_ui_elements_surfaces - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_elements_surfaces (`assistant_ui_elements_surfaces`)

Class: Community::AssistantUiElementsSurfaces::Component - BEM block `community-assistant_ui_elements_surfaces`.
- `kind:` (symbol) - one of shimmer|swap, default "shimmer" - shimmer (ShimmerLabel) or swap (SwapLabel).
- `active:` (any) - shimmer: true or false (default true). swap: the shown layer, 0 or 1 (default 0).
- `labels:` (any) - default [] - kind: :swap, the two labels as strings.
- `text:` (string) - kind: :shimmer, the label when no block is given.
Slots: layers (kind: :swap, one of its two labels (an icon and text, say); in place of labels:.; many; with_layer yields NOTHING to the block - no |param|, write content directly).
- PART `assistant-ui-elements-surfaces` - The span: the shimmering label, or the swap box | states: data-kind=shimmer|swap (the kind); data-shimmer (set while the shimmer runs)
- PART `assistant-ui-elements-surfaces-layer` - kind: :swap, one of the two stacked labels
- WIRING root: `community--assistant-ui-elements-surfaces` registers (if swap?); values active (if swap?), in_class (if swap?), out_class (if swap?); actions remember on turbo:before-morph-element (if swap?), morphed on turbo:morph-element (if swap?)
- WIRING layer: `community--assistant-ui-elements-surfaces` targets layer
- RULE: kind: :shimmer wraps the block (or text:) in a span the highlight sweeps while active: is true; the server flips it.
- RULE: kind: :swap takes two labels: (strings) or two with_layer blocks, and active: 0 or 1.
