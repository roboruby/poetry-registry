# community_astryx_component_button_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_button_group (`astryx_component_button_group`)

Class: Community::AstryxComponentButtonGroup::Component - BEM block `community-astryx_component_button_group`.
Content block REQUIRED (its buttons: poetry_button, or poetry_tooltip with a button as its trigger) - a blockless call raises.
- `disabled:` (boolean) - default false - Dims every member and stops it acting; the group keeps its one Tab stop.
- `elevation:` (symbol) - one of none|low|med|high, default "none" - A shadow under the whole group: :none, :low, :med or :high.
- `label:` (string) - required - The group's accessible name: what its buttons act on.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - A row (:horizontal) or a column (:vertical).
- PART `astryx-component-button-group` - Poetry's role=group button group, named by label:, with aria-disabled="true" while it is disabled | states: data-orientation=horizontal|vertical (the join axis); data-elevation=none|low|med|high (the group's shadow)
- WIRING root: `community--astryx-component-button-group` registers; actions keydown on keydown, repair on focusin, morphed on turbo:morph-element
- RULE: Members go in the block: poetry_button, or poetry_tooltip with a button as its trigger; never nest a group.
- RULE: label: names the group for what its buttons act on ("Clipboard actions"); it is required.
- RULE: Give every member the same variant (:secondary for the original's default look) and the same size: the group cannot set a size on its buttons.
