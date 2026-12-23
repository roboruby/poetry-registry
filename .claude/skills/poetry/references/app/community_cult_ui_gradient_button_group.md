# community_cult_ui_gradient_button_group - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_gradient_button_group (`cult_ui_gradient_button_group`)

Class: Community::CultUiGradientButtonGroup::Component - BEM block `community-cult_ui_gradient_button_group`.
- `active:` (string) - The selected item's id; the first item's when blank.
- `items:` (any) - The buttons, a list of { id:, label:, icon: } hashes: id: is what the change event carries, label: the button's name, icon: a Poetry icon name, or glyph: one of the original's drawings (dashboard, analytics, layers, storage). The original's four when blank.
- `label:` (string) - The nav's accessible name; "Main" when blank.
- PART `cult-ui-gradient-button-group` - The centred row; the controller rides here
- PART `cult-ui-gradient-button-group-body` - The scaled row holding the bezel, the nav and the toggle
- PART `cult-ui-gradient-button-group-bezel` - The rim drawn round the nav and the toggle
- PART `cult-ui-gradient-button-group-nav` - The named nav: the raised gradient tray of buttons
- PART `cult-ui-gradient-button-group-item` - One icon button; its value is the item's id, and the selected one carries aria-current="page"
- PART `cult-ui-gradient-button-group-indicator` - The selected button's well, ring and inner gap, slid by the controller
- PART `cult-ui-gradient-button-group-well` - The recessed well under the ring
- PART `cult-ui-gradient-button-group-ring` - The ring's frame, clipping the spinning gradient
- PART `cult-ui-gradient-button-group-spin` - The conic gradient that turns once every 3 seconds
- PART `cult-ui-gradient-button-group-gap` - The thin dark channel between the ring and the face
- PART `cult-ui-gradient-button-group-face` - The button's face, settling to full size and opacity when selected
- PART `cult-ui-gradient-button-group-edge` - The face's 1 px edge, shown once the indicator has arrived
- PART `cult-ui-gradient-button-group-glyph` - The icon's holder
- PART `cult-ui-gradient-button-group-tray` - The toggle's place beside the nav
- PART `cult-ui-gradient-button-group-toggle` - The theme toggle: a sun in dark, a moon in light
- PART `cult-ui-gradient-button-group-to-dark` - The toggle's name in light mode
- PART `cult-ui-gradient-button-group-to-light` - The toggle's name in dark mode
- WIRING root: `community--cult-ui-gradient-button-group` registers
- WIRING item: `community--cult-ui-gradient-button-group` actions select on click; targets item
- WIRING indicator: `community--cult-ui-gradient-button-group` targets indicator
- WIRING toggle: `community--cult-ui-gradient-button-group` actions toggleTheme on click
- RULE: items: is a list of { id:, label:, icon: } hashes; icon: is a Poetry icon name. glyph: in place of icon: names one of the original's drawings: dashboard, analytics, layers or storage. Without items: it shows the original's four.
- RULE: active: is the selected item's id, rendered by the server as aria-current; a click selects another and dispatches community--cult-ui-gradient-button-group:change with detail { id }.
- RULE: The toggle beside the nav flips the .dark class on <html>; render poetry_color_scheme_script in the layout head so the choice is stored and applied before first paint.
