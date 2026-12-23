# community_astryx_component_chat_layout_scroll_button - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_layout_scroll_button (`astryx_component_chat_layout_scroll_button`)

Class: Community::AstryxComponentChatLayoutScrollButton::Component - BEM block `community-astryx_component_chat_layout_scroll_button`.
- `button_attributes:` (any) - HTML attributes for the button itself, such as its Stimulus action, merged under its own.
- `expanded:` (boolean) - default "dynamic" - Whether the label shows; true when a label is given. Render false to expand it later by flipping data-expanded.
- `label:` (string) - Words beside the chevron that expand the pill ("New messages"); also its name.
- `visible:` (boolean) - default false - Shows the pill. Hidden, it is transparent, inert and collapsed.
- PART `astryx-component-chat-layout-scroll-button` - The row that centres the pill, 12px above what follows; inert while hidden | states: data-active=true|false (always - whether the pill shows); data-expanded=true|false (always - whether the label shows)
- PART `astryx-component-chat-layout-scroll-button-pill` - The round surface: popover fill, medium shadow, clips the button
- PART `astryx-component-chat-layout-scroll-button-label` - The label's words, shown while expanded
- PART `astryx-component-chat-layout-scroll-button-name` - The collapsed name, Scroll to bottom, for assistive tech
- RULE: visible: shows the pill; hidden it is transparent and inert. A controller flips data-active ("true"/"false") and inert on the root.
- RULE: label: expands the pill to show the words ("New messages"); without it the name is "Scroll to bottom". expanded: false renders the label hidden, for a controller to show later through data-expanded.
- RULE: The click is the button's: pass its wiring in button_attributes: (data: { action: ... }).
