# community_cult_ui_family_drawer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_family_drawer (`cult_ui_family_drawer`)

Class: Community::CultUiFamilyDrawer::Component - BEM block `community-cult_ui_family_drawer`.
- `close_button:` (boolean) - default true - Renders the round close button in the top corner.
- `default_view:` (string) - default "default" - The view the drawer opens on, and returns to on close.
- `open:` (boolean) - default false - Opens the drawer when the page arrives, for a drawer the server decides is open (Poetry's drawer open:).
Slots: trigger (The words of the pill that opens the drawer (keywords are Button props).; takes poetry_button props, not a block; with_trigger yields NOTHING to the block - no |param|, write content directly), views (The drawer's views, by name: with_view(:settings) { ... }. Only default_view: shows when the drawer opens. advance_to: and after: (seconds) move on to another view by itself.; many; with_view yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-family-drawer` - The root: the trigger and Poetry's drawer; the sheet's look keys on this slot
- PART `cult-ui-family-drawer-close` - The round close button, 32px in the top corner
- PART `cult-ui-family-drawer-content` - The box whose height follows the shown view
- PART `cult-ui-family-drawer-wrapper` - The padding round the views
- PART `cult-ui-family-drawer-stack` - Where the views sit; a leaving view lies over the new one
- PART `cult-ui-family-drawer-view` - One view, named by data-cult-ui-family-drawer-view; hidden unless shown | states: data-exiting (the view is leaving: out of the flow, over the new view, as it fades)
- PART `cult-ui-family-drawer-header` - header: an icon, the view's title and its description
- PART `cult-ui-family-drawer-title` - title: the view's heading, the dialog's name while it shows
- PART `cult-ui-family-drawer-description` - description: the view's muted copy, the dialog's description
- PART `cult-ui-family-drawer-button` - button: a full-width row on the muted surface
- PART `cult-ui-family-drawer-secondary-button` - secondary_button: a round action, coloured by its class:
- WIRING root: `community--cult-ui-family-drawer` registers; values default_view; actions navigate on click
- WIRING content: `community--cult-ui-family-drawer` targets content
- WIRING view: `community--cult-ui-family-drawer` targets view
- RULE: Every view is a with_view(name) block, and every view renders a title (drawer.title or drawer.header): it is the dialog's accessible name while the view shows.
- RULE: default_view: names the view the drawer opens on ("default" unless given); closing it returns there.
- RULE: A control switches views by naming one: drawer.button(to: :settings), drawer.secondary_button(to: :default), or data: { cult_ui_family_drawer_to: "settings" } on any button inside a view.
- RULE: secondary_button takes its colours through class: (bg-primary text-primary-foreground); it is bg-secondary when none are given.
- RULE: with_view(name, advance_to: :next, after: 3) moves on to the next view by itself 3 seconds after it shows.
