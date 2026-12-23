# community_cult_ui_direction_aware_tabs - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_direction_aware_tabs (`cult_ui_direction_aware_tabs`)

Class: Community::CultUiDirectionAwareTabs::Component - BEM block `community-cult_ui_direction_aware_tabs`.
- `label:` (string) - The tab list's accessible name.
- `rounded:` (string) - A radius class for the pill's corners; rounded-full when blank.
- `rounded_inner:` (string) - A radius class for the bubble behind the chosen tab, used only when rounded: is given (the bubble is rounded-full otherwise).
Slots: tabs (One tab: the label on its trigger, and its panel as the block.; many; with_tab yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-direction-aware-tabs` - The box round the pill and the panels: it clips the passing panels and springs to the new panel's height | states: data-direction=forward|backward (the way the last change went: forward to a later tab, backward to an earlier one)
- PART `cult-ui-direction-aware-tabs-bubble` - The bubble behind a tab, shown behind the chosen one
- WIRING root: `community--cult-ui-direction-aware-tabs` registers; actions change on poetry:tabs:change, settle on animationend, morphed on turbo:morph-element
- RULE: Declare each tab with with_tab(label) and its panel as the block; the first tab is shown at load.
- RULE: rounded: is a radius class for the pill; rounded_inner: one for the bubble, used only beside rounded:.
- RULE: The pill's colours are custom properties a class on the root sets: --cult-ui-direction-aware-tabs-list, -bubble, -text, -text-hover and -text-active.
