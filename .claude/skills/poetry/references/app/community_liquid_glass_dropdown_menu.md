# community_liquid_glass_dropdown_menu - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_dropdown_menu (`liquid_glass_dropdown_menu`)

Class: Community::LiquidGlassDropdownMenu::Component - BEM block `community-liquid_glass_dropdown_menu`.
- `align:` (symbol) - one of start|center|end, default "center" - The list's alignment against the button: :start, :center or :end.
- `content_class:` (string) - Classes merged onto the list's pane (min-w-56 widens it).
- `disabled:` (boolean) - default false - Disables the button.
- `from:` (symbol) - one of top|bottom, default "top" - With over: the way the menu comes into place: :top (from above) or :bottom.
- `modal:` (boolean) - default true - While open, a press outside closes it and the page does not scroll.
- `over:` (symbol) - one of center|edge - :center or :edge: the button itself unfolds into the menu (left out, the list swells out of it on a neck).
- `side:` (symbol) - one of top|right|bottom|left, default "bottom" - The side of the button the list opens on (it flips when there is no room).
- `side_offset:` (integer) - The gap in px between the button and the list (12, or 0 with over:).
- `tempo:` (symbol) - one of default|quick - :quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset.
- PART `liquid-glass-dropdown-menu` - Poetry's dropdown menu root, which lays out as its contents
- PART `liquid-glass-dropdown-menu-label` - The trigger's content, which sways with the glass and is spelled letter by letter with over:
- PART `liquid-glass-dropdown-menu-list` - Poetry's menu group that holds the rows: the list the glass fades in and carries
- WIRING root: `community--liquid-glass-dropdown-menu` registers; values over (if over), from, tempo (if tempo)
- WIRING trigger: `community--liquid-glass-dropdown-menu` targets trigger
- WIRING label: `community--liquid-glass-dropdown-menu` targets label
- RULE: Build it in the block: menu.with_trigger { "Actions" } is the button, then menu.with_item, menu.with_separator.
- RULE: Items are actions; a destructive one takes variant: :destructive. Choosing a value is a select, not this.
- RULE: An icon-only trigger needs with_trigger(label: "More"), its accessible name.
- RULE: The trigger is clear glass: put something behind it to bend (a pattern, an image), as the demo does.
