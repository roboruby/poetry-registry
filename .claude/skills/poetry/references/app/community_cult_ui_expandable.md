# community_cult_ui_expandable - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_expandable (`cult_ui_expandable`)

Class: Community::CultUiExpandable::Component - BEM block `community-cult_ui_expandable`.
Content block REQUIRED (the card: card_header, card_content, card_footer and regions) - a blockless call raises.
- `collapse_delay:` (integer) - default 0 - With hover_to_expand:, milliseconds before it collapses.
- `collapsed_size:` (any) - default {"width" => 320, "height" => 211} - The box while collapsed, { width:, height: } in px; a height left out follows the content.
- `expand_delay:` (integer) - default 0 - With hover_to_expand:, milliseconds before it expands.
- `expand_direction:` (symbol) - one of vertical|horizontal|both, default "vertical" - Which way the box springs: vertical keeps the collapsed width, horizontal the collapsed height, both springs both.
- `expanded:` (boolean) - default false - Renders the card expanded.
- `expanded_size:` (any) - default {"width" => 480, "height" => nil} - The box while expanded, { width:, height: } in px; a height left out follows the content.
- `hover_to_expand:` (boolean) - default false - Expands while the pointer or focus is in the card and collapses when it leaves; a click still toggles.
- `label:` (string) - The toggle's accessible name; "Toggle expand" when blank.
- PART `cult-ui-expandable` - The root: a group named cult-ui-expandable that anything inside can style on | states: data-state=collapsed|expanded (always)
- PART `cult-ui-expandable-card` - The box that springs between the two sizes; a click on it toggles | states: data-state=collapsed|expanded (always) | vars: --cult-ui-expandable-collapsed-width (the box's width while collapsed); --cult-ui-expandable-collapsed-height (the box's height while collapsed); --cult-ui-expandable-expanded-width (the box's width while expanded); --cult-ui-expandable-expanded-height (the box's height while expanded); --cult-ui-expandable-measured-height (the content's height, written by the controller when a height is left out)
- PART `cult-ui-expandable-frame` - The rounded frame centred in the box, narrower by a margin
- PART `cult-ui-expandable-toggle` - The real button under the frame's content: aria-expanded, Enter and Space; its focus ring rounds the frame
- PART `cult-ui-expandable-band` - The shadowed band round the surface
- PART `cult-ui-expandable-surface` - The card's surface, bg-card (bg-muted in dark)
- PART `cult-ui-expandable-clip` - Clips the content to the surface
- PART `cult-ui-expandable-body` - The block: a column of the card's parts, measured when a height is left out
- PART `cult-ui-expandable-header` - card_header: the padded top of the card
- PART `cult-ui-expandable-header-row` - The header's row, its children spread to the ends
- PART `cult-ui-expandable-content` - card_content: the card's main part, growing to fill it
- PART `cult-ui-expandable-footer` - card_footer: the bottom row
- PART `cult-ui-expandable-region` - region: opens from no height to its content's on the card's spring and is hidden while collapsed | states: data-state=collapsed|expanded (always); data-preset=fade|slide-up|slide-down|slide-left|slide-right|scale|rotate|blur-sm|blur-md|blur-lg (preset:); data-stagger (present with stagger:); data-keep-mounted (present with keep_mounted:); data-cult-ui-expandable-toggled (present once the controller has toggled the card) | vars: --cult-ui-expandable-stagger (with stagger:, the delay between children)
- PART `cult-ui-expandable-region-content` - The region's content: it enters with the preset, or each child in turn with stagger:
- WIRING root: `community--cult-ui-expandable` registers; values expanded, hover_to_expand, expand_delay, collapse_delay, measure (if)
- WIRING card: `community--cult-ui-expandable` actions toggle on click, enter on mouseenter, leave on mouseleave, enter on focusin, leave on focusout; targets card
- WIRING toggle: `community--cult-ui-expandable` targets toggle
- WIRING body: `community--cult-ui-expandable` targets body
- WIRING region: `community--cult-ui-expandable` targets region
- RULE: Lay the card out in the block with expandable.card_header, expandable.card_content and expandable.card_footer (each takes class: and a block).
- RULE: expandable.region(preset:, stagger:, stagger_children:, keep_mounted:) wraps what shows only while expanded; presets are fade, slide_up, slide_down, slide_left, slide_right, scale, rotate, blur_sm, blur_md, blur_lg. A footer that shows only expanded sits inside a region.
- RULE: Anything else that changes with the state reads the root's data-state with a Tailwind group-data-[state=expanded]/cult-ui-expandable: (or =collapsed) class; never a script of its own.
- RULE: collapsed_size: and expanded_size: are { width:, height: } in px; a height left out follows the content. expand_direction: :vertical keeps the collapsed width, :horizontal the collapsed height.
- RULE: label: names the toggle; give each card on a page its own. Controls inside the card act alone and never toggle it.
