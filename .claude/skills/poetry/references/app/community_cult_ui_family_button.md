# community_cult_ui_family_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_family_button (`cult_ui_family_button`)

Class: Community::CultUiFamilyButton::Component - BEM block `community-cult_ui_family_button`.
Content block REQUIRED (what the opened panel shows) - a blockless call raises.
- `close_label:` (string) - The toggle's name while the panel is open; "Close" when blank.
- `expanded:` (boolean) - default false - Renders the panel open.
- `open_label:` (string) - The toggle's name while the panel is closed; "Open" when blank.
- PART `cult-ui-family-button` - The root: it takes the button's place in the page | states: data-state=collapsed|expanded (always)
- PART `cult-ui-family-button-frame` - The outer border: the box's width springs here | states: data-state=collapsed|expanded (always)
- PART `cult-ui-family-button-ring` - The second nested border
- PART `cult-ui-family-button-ring-inner` - The third nested border
- PART `cult-ui-family-button-inner` - The fourth border, round the box
- PART `cult-ui-family-button-box` - The box whose height springs between 4rem and 250 px | states: data-state=collapsed|expanded (always)
- PART `cult-ui-family-button-content` - The block's content: hidden while closed, fading in after the box has opened
- PART `cult-ui-family-button-toggle` - The real button: aria-expanded, named by open_label: and close_label:
- PART `cult-ui-family-button-plus` - The plus in its rounded square, shown while closed
- PART `cult-ui-family-button-close` - The X in its round chip, shown while open
- WIRING root: `community--cult-ui-family-button` registers; values expanded, open_label, close_label
- WIRING toggle: `community--cult-ui-family-button` actions toggle on click; targets toggle
- WIRING content: `community--cult-ui-family-button` targets content
- RULE: The block is what the open button shows; keep it within 196 by 190 px, its bottom is where the toggle sits.
- RULE: open_label: and close_label: name the toggle while closed and open; they come from the host's locale by default.
- RULE: Position the button yourself (absolute right-4 bottom-4 in a relative frame); it grows from where it is.
