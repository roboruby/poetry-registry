# community_motion_primitives_toolbar_dynamic - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_toolbar_dynamic (`motion_primitives_toolbar_dynamic`)

Class: Community::MotionPrimitivesToolbarDynamic::Component - BEM block `community-motion_primitives_toolbar_dynamic`.
- `open:` (boolean) - default false - Renders the toolbar already open.
- `placeholder:` (string) - default "Search notes" - The search field's placeholder, also the search button's name.
- PART `motion-primitives-toolbar-dynamic` - The toolbar root; data-open is set while it is open
- PART `motion-primitives-toolbar-dynamic-bar` - The bordered bar that changes width
- PART `motion-primitives-toolbar-dynamic-folded` - The profile and search buttons
- PART `motion-primitives-toolbar-dynamic-unfolded` - The back button and the search field
- WIRING root: `community--motion-primitives-toolbar-dynamic` registers
- WIRING search: `community--motion-primitives-toolbar-dynamic` actions open on click; targets search
- WIRING back: `community--motion-primitives-toolbar-dynamic` actions close on click
- WIRING input: `community--motion-primitives-toolbar-dynamic` targets input
- WIRING folded: `community--motion-primitives-toolbar-dynamic` targets folded
- WIRING unfolded: `community--motion-primitives-toolbar-dynamic` targets unfolded
