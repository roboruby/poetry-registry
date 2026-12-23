# community_manifest_tag_select - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_manifest_tag_select (`manifest_tag_select`)

Class: Community::ManifestTagSelect::Component - BEM block `community-manifest_tag_select`.
- `mode:` (string) - default "multiple" - multiple or single.
- `selected:` (any) - The ids of the tags chosen on first render.
- `show_clear:` (boolean) - default true - Shows the Clear selection link while something is chosen.
- `show_validate:` (boolean) - default true - Shows the Validate button.
- `tags:` (any) - The tags as a list of { id:, label: } hashes.
- `validate_label:` (string) - default "Validate selection" - The Validate button's text.
- PART `manifest-tag-select` - The card holding the tags and actions
- PART `manifest-tag-select-tag` - One tag pill, data-selected when chosen
- WIRING root: `community--manifest-tag-select` registers; values multiple, label
- WIRING tag: `community--manifest-tag-select` actions toggle on click; targets tag
- WIRING clear: `community--manifest-tag-select` actions clear on click; targets clear
- WIRING validate: `community--manifest-tag-select` actions submit on click; targets validate
- RULE: tags: is a list of { id:, label: } hashes. With no tags: the demo tags show.
- RULE: selected: is a list of tag ids chosen on first render; mode: :single keeps at most one.
- RULE: Validate only dispatches community--manifest-tag-select:submit with { selected }; the host page posts the choice.
