# community_liquid_glass_menu - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_liquid_glass_menu (`liquid_glass_menu`)

Class: Community::LiquidGlassMenu::Component - BEM block `community-liquid_glass_menu`.
- `align:` (symbol) - one of start|center|end, default "start" - How the menu lines up with the button: :start, :center or :end.
- `content_class:` (string) - Classes merged onto the menu's pane (min-w-56 widens it).
- `disabled:` (boolean) - default false - Disables the button.
- `modal:` (boolean) - default true - While open, a press outside closes it and the page does not scroll.
- `side:` (symbol) - one of top|right|bottom|left, default "bottom" - The side of the button the menu lies on (it flips when there is no room).
- `side_offset:` (integer) - default 8 - The gap in px between the button and the menu.
- `tempo:` (symbol) - one of default|quick - :quick opens it in 250 ms and closes it in 200; :default, or the page's tempo when unset.
- PART `liquid-glass-menu` - The root, which lays out as its contents, around Poetry's dropdown menu
- PART `liquid-glass-menu-label` - The button's content, which sways with the glass and goes as the glass leaves it
- PART `liquid-glass-menu-list` - Poetry's menu group that holds the rows: the list the glass brings into focus
- PART `liquid-glass-menu-card` - The template of the liquid-glass-card each submenu wears
- WIRING root: `community--liquid-glass-menu` registers; values tempo (if tempo)
- WIRING trigger: `community--liquid-glass-menu` targets trigger
- WIRING card: `community--liquid-glass-menu` targets card
- RULE: Build it in the block: menu.with_trigger { "View" } is the button, then the rows of Poetry's dropdown menu.
- RULE: Use it for a menu with structure (checkbox and radio items, groups with a label, a submenu) or one that opens to a side.
- RULE: An icon-only trigger needs with_trigger(label: "More", class: "w-12 px-0"), its accessible name.
- RULE: The button is clear glass: put something behind it to bend (a pattern, an image), as the demo does.
