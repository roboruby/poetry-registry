# community_astryx_component_avatar_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_avatar_group (`astryx_component_avatar_group`)

Class: Community::AstryxComponentAvatarGroup::Component - BEM block `community-astryx_component_avatar_group`.
Content block REQUIRED (the avatars: group.avatar(...) and at most one group.overflow(count:)) - a blockless call raises.
- `label:` (string) - The group's accessible name; "Avatars" when unset.
- `shape:` (symbol) - one of circle|rounded|square, default "circle" - circle, rounded or square, for every avatar and the overflow indicator.
- `size:` (any) - one of xsm|sm|md|lg|xl|16|20|24|28|32|36|40|48|60|64|72|96|128|144|180, default "md" - xsm, sm, md, lg or xl (20, 24, 36, 48, 128px) or a pixel size, for every avatar and the overflow indicator.
- PART `astryx-component-avatar-group` - The role=group row, an inline flex box that pads its start by the overlap | states: data-size=xsm|sm|md|lg|xl|16|20|24|28|32|36|40|48|60|64|72|96|128|144|180 (always - the size as given); data-shape=circle|rounded|square (always - the shape) | vars: --astryx-component-avatar-group-overlap (The negative start margin of every avatar, a quarter of the size, set by data-size); --astryx-component-avatar-group-size (The avatar size in px, set by data-size)
- PART `astryx-component-avatar-group-overflow` - The "+N" indicator: a span (role=img) or, when it acts, a <button> | states: data-size (the group's size); data-shape (the group's shape); data-astryx-component-avatar-item (set on a button, the hook the arrow keys find)
- WIRING root: `community--astryx-component-avatar-group` registers; actions keydown on keydown, repair on focusin, morphed on turbo:morph-element
- RULE: Render the avatars in the block with group.avatar(...) and slice the list yourself; the group shows exactly what it is given.
- RULE: Never pass size: or shape: to group.avatar: the group's win. Put them on the group.
- RULE: group.overflow(count:) takes the real hidden count; text: only changes what is shown, never the accessible name.
- RULE: label: names the group for who it holds ("Reviewers"); it defaults to "Avatars".
