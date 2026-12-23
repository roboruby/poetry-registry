# community_astryx_component_nav_icon - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_nav_icon (`astryx_component_nav_icon`)

Class: Community::AstryxComponentNavIcon::Component - BEM block `community-astryx_component_nav_icon`.
- `icon:` (any) - default nil - A Lucide icon name drawn at 16px, stroke 1.5; a block replaces it.
- PART `astryx-component-nav-icon` - The 32px accent circle holding the icon
- RULE: icon: takes a Lucide name (:search); a block takes markup instead. Give one or the other.
- RULE: The mark is display only: for a link or a button, wrap it in one.
