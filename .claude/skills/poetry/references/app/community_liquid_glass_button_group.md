# community_liquid_glass_button_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_button_group (`liquid_glass_button_group`)

Class: Community::LiquidGlassButtonGroup::Component - BEM block `community-liquid_glass_button_group`.
Content block REQUIRED (its items: group.item, group.separator, group.text and nested group.group) - a blockless call raises.
- `material:` (symbol) - one of tinted|clear, default "tinted", required - :tinted is white, or the colour of the class's own bg-*; :clear bends the page behind it.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal", required - Side by side, or stacked (the arrow keys follow; set on the outermost group).
- `size:` (symbol) - one of sm|md|lg, default "md", required - :sm, :md or :lg: items 28, 32 or 40 px tall, a horizontal group 32, 40 or 48 px.
- `disabled:` (boolean) - default false - Stops every item from acting; they stay reachable with the arrow keys.
- `label:` (string) - The group's accessible name; the outermost group (the toolbar) should have one.
- `loop:` (boolean) - default true - Whether the arrow keys wrap from the last item to the first.
- `popup:` (boolean) - default false - The group a liquid-glass-menu opens out of: the menu's glass is its glass.
- `tempo:` (symbol) - one of default|quick - :quick changes a label or an icon in 250 ms instead of about 400 (:default).
- `tint:` (float) - Clear glass: how much tint covers what it shows, 0 (none) to 1 (solid); 0.6 when unset.
- PART `liquid-glass-button-group` - A group: the toolbar (outermost) or a group in it; one body of glass, or a row of bodies when it holds groups | states: data-orientation=horizontal|vertical (always - orientation:); data-size=sm|md|lg (always - size:); data-liquid-glass-ready (a body of glass, once its first frame is drawn); data-liquid-glass-tone=light|dark (clear glass, once measured)
- PART `liquid-glass-button-group-item` - An item: Poetry's ghost button, with no glass of its own; disabled, it carries aria-disabled, stays reachable and does not act | states: data-revealed (an item with reveal:, while its word is shown)
- PART `liquid-glass-button-group-icon` - An item's icon, before or after its label
- PART `liquid-glass-button-group-label` - An item's label, the content block
- PART `liquid-glass-button-group-reveal` - An item's icon and its word, for reveal:
- PART `liquid-glass-button-group-word` - The word of reveal:, as wide as it is open
- PART `liquid-glass-button-group-word-text` - The word itself
- PART `liquid-glass-button-group-separator` - Poetry's separator between items, turned across the group
- PART `liquid-glass-button-group-text` - Text that is not a button: a unit, a branch, a count
- WIRING root: `poetry--core--roving-focus` (if toolbar?) registers; values orientation, loop; actions keydown on keydown | `community--liquid-glass-button-group` (if toolbar?) registers
- WIRING reveal_item: `community--liquid-glass-button-group` actions enter on pointerenter, leave on pointerleave, focus on focus, blur on blur; targets reveal
- WIRING word: `community--liquid-glass-button-group` targets word
- WIRING swap_item: `community--liquid-glass-button` registers
- WIRING swap: `community--liquid-glass-button` targets swap
- BEHAVIOR roving_focus (on root) - Arrow, Home and End keys move focus across the group's items.
- RULE: The block is given the group: <%= group.item { "Archive" } %>, group.separator, group.text { ... } and group.group { |inner| ... } render where they are written; nest with group.group, never a second helper.
- RULE: Name the outermost group (label: "Message"): it is the toolbar, one Tab stop with the arrow keys between items.
- RULE: Tinted glass is white unless class: brings a bg-* and a text-* class; material: :clear bends the page behind it.
- RULE: An icon item needs label: (its accessible name) or reveal: "Back" (a word shown under the pointer or focus).
- RULE: Never put a liquid_glass_button inside: the items lie in the group's glass and have none of their own.
