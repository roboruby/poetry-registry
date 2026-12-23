# community_kibo_ui_choicebox - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_choicebox (`kibo_ui_choicebox`)

Class: Community::KiboUiChoicebox::Component - BEM block `community-kibo_ui_choicebox`.
- `disabled:` (boolean) - default false - Disables every card.
- `items:` (any) - The cards, a list of { value:, title:, subtitle:, description:, disabled: } hashes: value: is what the form posts, title: the card's heading, subtitle: muted text after it, description: the muted line under it, disabled: true keeps the card from being chosen.
- `label:` (string) - default "Choices" - The group's accessible name.
- `name:` (string) - required - The form field name the chosen value posts under.
- `value:` (string) - The chosen card's value; none is chosen when blank.
- PART `kibo-ui-choicebox` - Poetry's radio group, the cards stacked full width | states: data-disabled (disabled: is set)
- PART `kibo-ui-choicebox-subtitle` - The muted, smaller text after a card's title
- RULE: items: is a list of { value:, title:, subtitle:, description:, disabled: } hashes, one card each; value: is what the form posts under name:, subtitle: is the muted text after the title.
- RULE: Name the group with label:. Side by side is a class on the root, such as class: "grid-cols-2".
- RULE: It is Poetry's radio group: arrow keys move the choice, the group is one Tab stop, and a choice fires the radio group's own change event.
