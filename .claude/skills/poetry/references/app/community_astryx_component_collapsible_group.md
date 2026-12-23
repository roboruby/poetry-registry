# community_astryx_component_collapsible_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_collapsible_group (`astryx_component_collapsible_group`)

Class: Community::AstryxComponentCollapsibleGroup::Component - BEM block `community-astryx_component_collapsible_group`.
Content block REQUIRED (the collapsibles: group.collapsible(value:, label:) for each) - a blockless call raises.
- `chevron_position:` (symbol) - one of start|end, default "end" - start puts the chevron before the label, end after it.
- `density:` (symbol) - one of compact|balanced|spacious - compact, balanced or spacious: the rows' block padding of 4, 8 or 12px. Unset, the rows are unpadded.
- `dividers:` (boolean) - default false - A column with a hairline above every collapsible but the first; density defaults to balanced.
- `type:` (symbol) - one of single|multiple, default "single" - single closes the others when one opens; multiple lets any number stay open.
- `value:` (any) - What is open at first: a string for single, a list of strings for multiple.
- PART `astryx-component-collapsible-group` - The root: a display: contents element that carries the controller, a column with dividers | states: data-type=single|multiple (always); data-density=compact|balanced|spacious (set with density: or dividers:); data-dividers (set when dividers: is true); data-chevron-position=start|end (always)
- PART `astryx-component-collapsible-group-item` - One collapsible's root, with its value in data-value | states: data-density=compact|balanced|spacious (set with density: or dividers:); data-divided (set when the group draws dividers)
- WIRING root: `community--astryx-component-collapsible-group` registers; actions changed on poetry:state-change
- RULE: Render every disclosure with group.collapsible(value:, label:) { panel }, each with its own value.
- RULE: A collapsible opens only when the group's value: holds its value; the original's default-open is value:.
- RULE: Use type: :single for an accordion and :multiple to let several stay open.
- RULE: dividers: true is for bare rows on one surface; give card-wrapped rows none, each card separates itself.
- RULE: label_size: :body (14px) is for rows that share a surface; the default :large is a heading of its own surface.
