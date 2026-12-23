# community_cult_ui_halo_badge - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_halo_badge (`cult_ui_halo_badge`)

Class: Community::CultUiHaloBadge::Component - BEM block `community-cult_ui_halo_badge`.
Content block REQUIRED (the badge's label) - a blockless call raises.
- `variant:` (symbol) - one of default|secondary|destructive|outline|ghost|link, default "default", required - default, secondary, destructive and outline are rimmed; ghost and link are Poetry's plain badge.
- `interactive:` (boolean) - default true - Hovering the badge brightens the rim, firms the fill and deepens the border and shadow.
- `live:` (boolean) - default false - A leading status dot that pulses (held lit under reduced motion).
- `press_scale:` (boolean) - default true - A small scale-down while the badge is pressed (needs interactive:).
- `tabular_nums:` (boolean) - default false - Tabular figures; a single-digit label becomes a 20px circle, more digits keep a 20px minimum width.
- `translucent:` (boolean) - default true - A frosted surface with the underglow behind it; false paints it solid in the card colour.
- PART `cult-ui-halo-badge` - The root | states: data-variant=default|secondary|destructive|outline|ghost|link (always - the variant); data-translucent=true|false (always - translucent:); data-interactive=true|false (always - interactive:)
- PART `cult-ui-halo-badge-underglow` - The ambient glow behind the pill, clipped to it, when translucent
- PART `cult-ui-halo-badge-underglow-layers` - The glow's two ramps, dimmed under reduced motion
- PART `cult-ui-halo-badge-underglow-warm` - The warm radial ramp
- PART `cult-ui-halo-badge-underglow-cool` - The cool radial ramp
- PART `cult-ui-halo-badge-frame` - The 1px frame the rim shows through
- PART `cult-ui-halo-badge-rim` - The rim layer, clipped to the pill
- PART `cult-ui-halo-badge-glow` - The rim's bottom half: its opacity rises while the badge is hovered
- PART `cult-ui-halo-badge-blob-primary` - The widest blob, travelling over 6 seconds
- PART `cult-ui-halo-badge-blob-secondary` - The warm blob, travelling over 5 seconds
- PART `cult-ui-halo-badge-blob-tertiary` - The cool blob, travelling over 4 seconds
- PART `cult-ui-halo-badge-surface` - The frosted pill holding the dot and the label | states: data-shape=label|circle|count (always - label, circle or count)
- PART `cult-ui-halo-badge-body` - The label
- PART `cult-ui-halo-badge-dot` - The live dot
- RULE: The label is the block: cult_ui_halo_badge(variant: :secondary) { "Beta" }.
- RULE: variant: is default, secondary, destructive or outline for the rimmed pill; ghost and link render as Poetry's plain badge.
- RULE: A count is tabular_nums: true with the number as the label; one digit becomes a circle.
