# community_astryx_component_toggle_button_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_toggle_button_group (`astryx_component_toggle_button_group`)

Class: Community::AstryxComponentToggleButtonGroup::Component - BEM block `community-astryx_component_toggle_button_group`.
Content block REQUIRED (the members: group.toggle(value:, label:) for each) - a blockless call raises.
- `disabled:` (boolean) - default false - Disables every member.
- `label:` (string) - required - The group's accessible name (aria-label), never shown.
- `orientation:` (symbol) - one of horizontal|vertical, default "horizontal" - horizontal wraps the members in a row; vertical stacks them.
- `size:` (symbol) - one of sm|md|lg, default "md" - The members' default size: sm, md or lg (28, 32 and 36px).
- `type:` (symbol) - one of single|multiple, default "single" - single presses one member at a time; multiple presses any number.
- `value:` (any) - The pressed member's value (single, or nil), or an array of values (multiple).
- PART `astryx-component-toggle-button-group` - The role=group row of toggles; it also carries the astryx-component-toggle-button scope class | states: data-type=single|multiple (always); data-orientation=horizontal|vertical (always)
- WIRING root: `community--astryx-component-toggle-button-group` registers
- WIRING member: `community--astryx-component-toggle-button-group` targets member
- RULE: Declare the members with group.toggle(value:, label:, ...). <% group.toggle %> lines alone draw a row; inside host markup (a wrapper, an overflow list's list.item) write <%= group.toggle %> where each goes.
- RULE: label: names the group for assistive technology and is never shown.
- RULE: Pass the pressed members as value: (a string or nil for single, an array for multiple), not as a pressed: on a member.
- RULE: Icon-only members pass icon_only: true; the label is then the toggle's accessible name.
