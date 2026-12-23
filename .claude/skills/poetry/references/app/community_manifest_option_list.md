# community_manifest_option_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_option_list (`manifest_option_list`)

Class: Community::ManifestOptionList::Component - BEM block `community-manifest_option_list`.
- `confirm_label:` (string) - default "Confirm" - The Confirm button's text.
- `multiple:` (boolean) - default false - Lets several options be chosen.
- `options:` (any) - The options as a list of { label:, description:, icon:, disabled: } hashes.
- `selected:` (any) - The index (or list of indexes) chosen on first render.
- `submit:` (boolean) - default true - Shows the Confirm button.
- PART `manifest-option-list` - The card holding the pills and Confirm
- PART `manifest-option-list-pill` - One option pill, data-selected when chosen
- WIRING root: `community--manifest-option-list` registers; values multiple
- WIRING pill: `community--manifest-option-list` actions toggle on click; targets pill
- WIRING confirm: `community--manifest-option-list` actions submit on click; targets confirm
- RULE: options: is a list of { label:, description:, icon:, disabled: } hashes; icon: is a lucide name. With no options: the demo shipping choices show.
- RULE: selected: is an index (single) or a list of indexes (multiple) chosen on first render.
- RULE: Confirm only dispatches community--manifest-option-list:submit with { selected }; the host page posts the choice.
