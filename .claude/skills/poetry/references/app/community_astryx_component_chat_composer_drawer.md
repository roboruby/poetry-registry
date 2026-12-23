# community_astryx_component_chat_composer_drawer - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_composer_drawer (`astryx_component_chat_composer_drawer`)

Class: Community::AstryxComponentChatComposerDrawer::Component - BEM block `community-astryx_component_chat_composer_drawer`.
- `collapsed:` (boolean) - default false - Starts the drawer collapsed. Only with count:.
- `count:` (integer) - The item count shown in the collapsed badge. Given, the drawer has a collapse toggle.
- `label:` (string) - The noun beside the count and in the toggle's name; Items by default.
Slots: collapsed_summary (Content shown in the toggle row while collapsed, in place of the count badge and label.).
- PART `astryx-component-chat-composer-drawer` - The surface tucked under the composer's body | states: data-collapsed (collapsed - the summary shows, the content is inert)
- PART `astryx-component-chat-composer-drawer-toggle` - The toggle row, role=button, aria-expanded false while collapsed; present with count:
- PART `astryx-component-chat-composer-drawer-summary` - The collapsed summary, cross-fading with the handle
- PART `astryx-component-chat-composer-drawer-count` - The count in the default summary's badge
- PART `astryx-component-chat-composer-drawer-summary-label` - The label in the default summary
- PART `astryx-component-chat-composer-drawer-handle` - The 20x2 bar shown while expanded
- PART `astryx-component-chat-composer-drawer-content-grid` - The row that goes from 1fr to 0fr
- PART `astryx-component-chat-composer-drawer-content` - The wrapping flow of the content
- WIRING root: `community--astryx-component-chat-composer-drawer` (if collapsible?) registers; values expand_label, collapse_label
- WIRING toggle: `community--astryx-component-chat-composer-drawer` actions toggle on click, press on keydown; targets toggle
- WIRING content_grid: `community--astryx-component-chat-composer-drawer` targets content
- RULE: count: adds the collapse toggle; without it the drawer has none and always shows its content.
- RULE: label: names the toggle (Expand <label>, Collapse <label>) and sits beside the count; Items by default.
- RULE: collapsed: true starts collapsed; the browser keeps the state after that.
- RULE: with_collapsed_summary replaces the count badge and label with content of the host's own.
