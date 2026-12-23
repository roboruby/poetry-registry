# community_astryx_component_radio_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_radio_list (`astryx_component_radio_list`)

Class: Community::AstryxComponentRadioList::Component - BEM block `community-astryx_component_radio_list`.
Content block REQUIRED (the rows: list.item(label: ..., value: ...) for each) - a blockless call raises.
- `description:` (string) - Help text under the label, which also describes the group.
- `disabled:` (boolean) - default false - Holds and dims every row; the radios stay focusable and post nothing.
- `disabled_message:` (string) - With disabled:, why: a tooltip above the group on hover and on keyboard focus.
- `id:` (string) - The group's DOM id; the label's, description's, status's and rows' ids start with it.
- `label:` (string) - required - The group's label, which names it; always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `label_tooltip:` (string) - Help shown by an info tip after the label.
- `live_status:` (boolean) - default false - The status can change in the browser: a host's script writes the field's status and message values (astryx-component-field's live_status:).
- `name:` (string) - The form name the radios share; the checked row posts its value under it.
- `optional:` (boolean) - default false - The "∙ Optional" mark; it wins over required:.
- `orientation:` (symbol) - one of vertical|horizontal, default "vertical" - vertical is a column 8px apart; horizontal a row 20px apart that wraps.
- `required:` (boolean) - default false - The "∙ Required" mark and native required on every radio, so the browser blocks a submit with none chosen.
- `size:` (symbol) - one of sm|md, default "md" - The circle: md 24px, sm 20px.
- `status:` (symbol) - one of error|warning|success - error, warning or success; error sets aria-invalid on the group and on required radios.
- `status_message:` (string) - The status's message, under the group with its glyph.
- `value:` (string) - The checked row's value; none leaves every radio unchecked.
- PART `astryx-component-radio-list` - The role=radiogroup holding the rows, named by the label and described by the description | states: data-orientation=vertical|horizontal (always); data-size=sm|md (always); data-disabled=true (set when disabled: is)
- PART `astryx-component-radio-list-trigger` - With a disabled message, the tooltip's trigger round the group (it takes the tooltip's slot, tooltip-trigger)
- PART `astryx-component-radio-list-label` - A row's label: a <label> for its radio whose hit area covers the row
- PART `astryx-component-radio-list-description` - A row description's hidden copy, which describes its radio
- PART `astryx-component-radio-list-reason` - The disabled message's hidden copy, which describes the group and each radio
- PART `astryx-component-radio-list-control` - The circle's box, holding the indicator and the transparent radio over it
- PART `astryx-component-radio-list-input` - The native radio, the row's one focusable control
- WIRING root: `community--astryx-component-radio-list` registers | `community--astryx-component-field` targets control (if live_status)
- WIRING input: `community--astryx-component-field` targets invalid (if live_required?)
- RULE: Render the rows in the block with list.item(label:, value:, ...); every row needs value:.
- RULE: value: is the one checked value; leave it out for nothing checked. Give the list name: to post it.
- RULE: Explain a disabled list with disabled_message:, never by wrapping it in a tooltip.
- RULE: A row's whole surface chooses its radio; put a link or a button in with_end_content, never in the label.
- RULE: Listen for community--astryx-component-radio-list:change (detail: { value }) to follow the choice.
