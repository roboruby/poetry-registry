# community_cult_ui_mock_browser_window - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_mock_browser_window (`cult_ui_mock_browser_window`)

Class: Community::CultUiMockBrowserWindow::Component - BEM block `community-cult_ui_mock_browser_window`.
- `header_style:` (symbol) - one of minimal|full, default "minimal" - minimal draws the lights alone (grey rings, but in chrome); full lights them and adds the address bar.
- `show_sidebar:` (boolean) - default false - Shows the sidebar.
- `sidebar_items:` (any) - The sidebar's items, hashes of label:, active:, badge: and icon: (a Poetry icon name); without them the original's four (Dashboard, Analytics, Settings, Profile).
- `sidebar_position:` (symbol) - one of left|right|top|bottom, default "left" - Where the sidebar sits: left, right, or top or bottom as a 4rem bar with the items in a row.
- `size:` (symbol) - one of sm|md|lg|xl, default "md" - The window's height and widest width: sm (16rem, 24rem), md (20rem, 42rem), lg (24rem, 56rem) or xl (32rem, 72rem); the sidebar is 8 to 16rem wide with it.
- `url:` (string) - default "https://example.com" - The address bar's text.
- `variant:` (symbol) - one of generic|chrome|safari, default "generic" - The window's look: generic and safari draw ringed lights and a rounded address bar, chrome bare lights and a pill.
- PART `cult-ui-mock-browser-window` - The window: its height and widest width come from size:, and it fades out over its lower half | states: data-variant=generic|chrome|safari (always - the look); data-header-style=minimal|full (always - the header); data-size=sm|md|lg|xl (always - the size); data-show-sidebar=true|false (always - whether the sidebar shows); data-sidebar-position=left|right|top|bottom (always - the sidebar's side)
- PART `cult-ui-mock-browser-window-header` - The bar across the top
- PART `cult-ui-mock-browser-window-lights` - The three window lights, decoration
- PART `cult-ui-mock-browser-window-close` - The left light, red when lit
- PART `cult-ui-mock-browser-window-minimize` - The middle light, yellow when lit
- PART `cult-ui-mock-browser-window-zoom` - The right light, green when lit
- PART `cult-ui-mock-browser-window-close-mark` - The dash a lit close light shows under the pointer
- PART `cult-ui-mock-browser-window-minimize-mark` - The dash a lit minimize light shows under the pointer
- PART `cult-ui-mock-browser-window-zoom-mark` - The square a lit zoom light shows under the pointer
- PART `cult-ui-mock-browser-window-address` - The address bar's place, hidden under a minimal header
- PART `cult-ui-mock-browser-window-address-bar` - The address bar: a lock and the address
- PART `cult-ui-mock-browser-window-lock` - The lock before the address
- PART `cult-ui-mock-browser-window-url` - The address, cut short with an ellipsis
- PART `cult-ui-mock-browser-window-body` - Everything under the header: the sidebar and the main area
- PART `cult-ui-mock-browser-window-sidebar` - The sidebar, on the side data-sidebar-position names
- PART `cult-ui-mock-browser-window-sidebar-list` - The sidebar's items, in a column (in a row at top or bottom)
- PART `cult-ui-mock-browser-window-sidebar-item` - One item | states: data-active (active: is true)
- PART `cult-ui-mock-browser-window-sidebar-icon` - An item's icon
- PART `cult-ui-mock-browser-window-sidebar-label` - An item's label
- PART `cult-ui-mock-browser-window-sidebar-badge` - An item's badge
- PART `cult-ui-mock-browser-window-content` - The main area, holding the content block
- WIRING root: `community--cult-ui-mock-browser-window` registers; actions command on command
- WIRING url: `community--cult-ui-mock-browser-window` targets url
- RULE: The content block fills the window's main area, which has no padding of its own: give the content its own padding. size: sets the height (sm 16rem to xl 32rem) and the widest width; add w-full where it sits in a flex row.
- RULE: sidebar_items: are hashes of label:, active:, badge: and icon: (a Poetry icon name). The sidebar is drawn when show_sidebar: is true or sidebar_items: are given, so a control can show it later.
- RULE: With an id:, a control with data-cult-ui-mock-browser-window-for: the id and data-cult-ui-mock-browser-window-option: an option's name (variant, header_style, size, show_sidebar, sidebar_position, url) changes it at once: a poetry_select, a poetry_switch or a text input. A button with command: "--configure", commandfor: the id and a value such as "variant=safari&size=md" sets several.
