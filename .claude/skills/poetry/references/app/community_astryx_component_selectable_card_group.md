# community_astryx_component_selectable_card_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_selectable_card_group (`astryx_component_selectable_card_group`)

Class: Community::AstryxComponentSelectableCardGroup::Component - BEM block `community-astryx_component_selectable_card_group`.
Content block REQUIRED (the cards: group.card(value: ..., label: ...) { content } for each) - a blockless call raises.
- `description:` (string) - Help text under the label, which also describes the group.
- `disabled:` (boolean) - default false - Dims every card; they stay focusable through aria-disabled, refuse every change and post nothing.
- `id:` (string) - The group's DOM id; the label's and description's ids start with it.
- `label:` (string) - required - The group's label, which names it; always rendered for assistive technology.
- `label_hidden:` (boolean) - default false - Keeps the label and the description for assistive technology only.
- `name:` (string) - The form name: one choice posts its value under it, several post name[].
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal wraps the cards in rows 12px apart; vertical stacks them.
- `type:` (symbol) - one of single|multiple, default "single" - single: a radio group, one value. multiple: a group of checkboxes, any number of values.
- `value:` (any) - The chosen value (single), or the array of chosen values (multiple); none leaves every card off.
- PART `astryx-component-selectable-card-group` - The role=radiogroup (single) or role=group (multiple) laying out the cards, named by the label and described by the description | states: data-orientation=horizontal|vertical (always); data-type=single|multiple (always)
- PART `astryx-component-selectable-card-group-blank` - Several with name:, the blank name[] posted before the chosen values
- WIRING root: `community--astryx-component-selectable-card-group` registers
- RULE: Render the cards in the block with group.card(value:, label:, ...) { content }; every card needs value: and a label: naming its option.
- RULE: value: is the chosen value (one choice) or the array of chosen values (type: :multiple); leave it out for none.
- RULE: Give the group name: to post it: one choice posts the value under name, several post name[].
- RULE: The whole card is the radio or checkbox: never put buttons or links in a card's content.
- RULE: Listen for community--astryx-component-selectable-card-group:change (detail: { value }) to follow the choice.
