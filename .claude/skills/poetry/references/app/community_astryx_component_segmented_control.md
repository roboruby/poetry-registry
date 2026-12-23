# community_astryx_component_segmented_control - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_segmented_control (`astryx_component_segmented_control`)

Class: Community::AstryxComponentSegmentedControl::Component - BEM block `community-astryx_component_segmented_control`.
Content block REQUIRED (the segments: control.item(value:, label:) for each) - a blockless call raises.
- `disabled:` (boolean) - default false - Dims the control and blocks every choice; the selected segment keeps the Tab stop.
- `disabled_message:` (string) - With disabled: true, why: a tooltip above the control on hover and focus.
- `label:` (string) - required - The control's accessible name (aria-label), never shown.
- `layout:` (symbol) - one of hug|fill, default "hug" - hug sizes the control to its segments, capped at its container; fill stretches the segments equally across it.
- `size:` (symbol) - one of sm|md|lg, default "md" - sm, md or lg: segments 24, 28 and 32px tall on a 2px track.
- `value:` (string) - The selected segment's value.
- PART `astryx-component-segmented-control` - Poetry's role=radiogroup toggle group on its tinted track; its ::after is the selected segment's pill. With disabled_message: it is the tooltip's trigger and takes that slot | states: data-layout=hug|fill (always); data-size=sm|default|lg (Poetry's toggle size for sm, md and lg); data-disabled (set when the whole control is disabled (aria-disabled="true" beside it))
- PART `astryx-component-segmented-control-icon` - A segment's icon box: 14, 16 or 18px by size
- PART `astryx-component-segmented-control-label` - A segment's visible label, cut with an ellipsis when narrow
- WIRING root: `community--astryx-component-segmented-control` registers; actions follow on poetry--core--roving-focus:entry
- RULE: Declare the segments in the block with control.item(value:, label:, ...); nothing else goes in it.
- RULE: label: names the control for assistive technology and is never shown; every item's label: names its segment, shown unless label_hidden: true.
- RULE: Use it for two to five views or modes that are all visible at once; page navigation is tabs.
- RULE: A disabled control that needs a reason takes disabled_message:, never a tooltip wrapped round it.
