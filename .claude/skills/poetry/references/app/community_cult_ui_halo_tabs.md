# community_cult_ui_halo_tabs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_tabs (`cult_ui_halo_tabs`)

Class: Community::CultUiHaloTabs::Component - BEM block `community-cult_ui_halo_tabs`.
- `default:` (string) - The value of the tab shown at load; the first enabled tab when blank.
- `label:` (string) - The tab list's accessible name.
- `variant:` (symbol) - one of underline|pill, default "underline" - underline is a ruled list with a two pixel gradient line; pill is a frosted capsule with a lit pill.
Slots: tabs (One tab: the label on its trigger, an optional value: and disabled:, and its panel as the block.; many; with_tab yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-halo-tabs` - The root: Poetry's tabs and the indicator over them | states: data-variant=underline|pill (always - variant:); data-placed (the controller has placed the indicator over the chosen trigger)
- PART `cult-ui-halo-tabs-indicator` - The gradient indicator, placed over the chosen trigger
- PART `cult-ui-halo-tabs-fill` - The pill's lit capsule (pill only)
- PART `cult-ui-halo-tabs-tint` - The pill's multiplied gradient (pill only)
- PART `cult-ui-halo-tabs-glow` - The pill's blurred glow strip (pill only)
- WIRING root: `community--cult-ui-halo-tabs` registers; actions change on poetry:tabs:change, morphed on turbo:morph-element
- RULE: Declare each tab with with_tab(label, value:) and its panel as the block; value: defaults to the tab's position and default: names the tab shown at load.
- RULE: variant: is :underline (a ruled list) or :pill (a frosted capsule); the gradient indicator is the original's colours in both schemes.
