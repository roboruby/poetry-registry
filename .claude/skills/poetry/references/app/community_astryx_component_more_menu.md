# community_astryx_component_more_menu - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_more_menu (`astryx_component_more_menu`)

Class: Community::AstryxComponentMoreMenu::Component - BEM block `community-astryx_component_more_menu`.
- `align:` (symbol) - default "start" - The menu's edge against the button: :start, :center or :end.
- `content_class:` (string) - Classes joined to the menu panel's own (the dropdown menu restyle's and its size's).
- `disabled:` (boolean) - default false - Dims the button to half; it opens nothing.
- `icon:` (any) - A Lucide name or markup drawn in place of the three dots.
- `label:` (string) - The button's name and its tooltip; "More options" when blank.
- `modal:` (boolean) - default true - While the menu is open, pointer interaction outside it is blocked; false keeps the page live.
- `open:` (boolean) - default false - Renders the menu already open.
- `side:` (symbol) - default "bottom" - The side of the button the menu opens on: :top, :right, :bottom or :left.
- `size:` (symbol) - one of sm|md|lg, default "md" - The button's size, :sm (28px), :md (32px) or :lg (36px), square; the menu's rows take the same size.
- `variant:` (symbol) - one of default|secondary|ghost|destructive, default "ghost" - The button's look: :default, :secondary, :ghost or :destructive.
- WIRING wrapper: `community--astryx-component-more-menu` registers; actions pointerMove on pointermove, focusIn on focusin
- RULE: Build the rows in the block with menu.with_item { "Edit" }, menu.with_separator and menu.with_group.
- RULE: The button is icon-only: give it a label: that names the menu ("Document actions"), not "Menu".
- RULE: Do not nest it in a <p>: the tooltip's root is a div.
