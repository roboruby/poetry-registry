# community_astryx_component_side_nav - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_side_nav (`astryx_component_side_nav`)

Class: Community::AstryxComponentSideNav::Component - BEM block `community-astryx_component_side_nav`.
Content block REQUIRED (the navigation: nav.section and nav.item rows) - a blockless call raises.
- `button:` (boolean) - default true - With collapsible: true, puts the collapse button first in the footer icons; false leaves it for nav.collapse_button wherever the page puts it.
- `collapse_label:` (string) - The collapse button's name while expanded; "Collapse sidebar" when blank.
- `collapsed:` (boolean) - default false - With collapsible: true, starts as the rail.
- `collapsible:` (boolean) - default false - Adds the collapse button, which narrows the column to a rail of icons.
- `expand_label:` (string) - The collapse button's name while a rail; "Expand sidebar" when blank.
- `label:` (string) - The navigation landmark's name; "Side navigation" when blank.
- `resizable:` (any) - default false - true (260px, 180 to 480) or { default_width:, min_width:, max_width:, auto_save_id: }: a resize handle over the end edge. auto_save_id: names the key the width is saved under; without it nothing is saved.
Slots: header (Held at the top: the product's name, usually nav.heading(heading:, href:).), top_content (Held below the header: a create button, a search field.), footer (Held at the bottom above the icons: a section of rows, a promotion.), footer_icons (The row of icon buttons at the bottom, after the collapse button.).
- PART `astryx-component-side-nav` - The <nav> landmark, 260px wide (48px as a rail) and as tall as its container | states: data-collapsible (set with collapsible: true); data-collapsed (set while the column is the rail); data-resizable (set with resizable:; the resize handle is its last child)
- PART `astryx-component-side-nav-sticky-top` - The header and the top content, held at the top
- PART `astryx-component-side-nav-header` - The header slot, display: contents
- PART `astryx-component-side-nav-top` - The top content
- PART `astryx-component-side-nav-content` - The navigation, which scrolls
- PART `astryx-component-side-nav-sticky-bottom` - The footer and the footer icons, held at the bottom
- PART `astryx-component-side-nav-footer` - The footer slot, display: contents
- PART `astryx-component-side-nav-footer-icons` - The row of the collapse button and the footer icons
- PART `astryx-component-side-nav-section` - A section: role=group named by its title
- PART `astryx-component-side-nav-item` - A row and its nested group | states: data-depth (how deep it is nested, 0 at the top); data-has-icon (set when it has an icon)
- PART `astryx-component-side-nav-row` - A row's link or button (tooltip-trigger in a rail with its tooltip), or the div holding a row's link beside its toggle and actions | states: data-selected (set on the current page's row); data-size (sm, md or lg)
- PART `astryx-component-side-nav-group` - A row's nested rows, role=group | states: data-state (open or closed)
- PART `astryx-component-side-nav-heading` - The heading: a div, a link, or the menu's button | states: data-links (set when a line links on its own, or a menu sits beside a link: the div holds the links); data-menu (set when the heading has a menu)
- WIRING root: `community--astryx-component-side-nav` registers; values collapsed; actions command on command, resizeKey on keydown (if resizable?), resizeDoubleClick on dblclick (if resizable?), resizePointerMove on pointermove (if resizable?), resizePointerUp on pointerup (if resizable?), resizePointerCancel on pointercancel (if resizable?)
- WIRING collapse_button: `community--astryx-component-side-nav` actions toggle on click
- WIRING group_toggle: `community--astryx-component-side-nav` actions toggleGroup on click
- WIRING rail: `community--astryx-component-side-nav` actions railPointerMove on pointermove, railFocus on focus
- RULE: Build the navigation in the block with nav.section(title:) { nav.item(label:, ...) }; nav.item with a block nests rows.
- RULE: Mark the current page with selected: true on its row; it carries aria-current="page".
- RULE: The header slot takes nav.heading(heading:, href:); a block on nav.heading gives it a menu of with_item rows; superheading_href: and subheading_href: make those lines links of their own.
- RULE: A collapse button outside the nav is poetry_button(**Community::AstryxComponentSideNav::Component.collapse_button_options(controls: <the nav's id:>)); give that nav collapsible: true and button: false.
- RULE: Give every row an icon: in a collapsible nav; the rail shows only rows with an icon.
- RULE: end_content: is passive (a badge, a count); controls go in actions:.
- RULE: resizable: true or { default_width:, min_width:, max_width: } adds the resize handle; never compose astryx_component_resize_handle beside the nav yourself. Give the nav an id: to keep the width across visits.
