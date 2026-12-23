# community_astryx_component_chat_layout - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_layout (`astryx_component_chat_layout`)

Class: Community::AstryxComponentChatLayout::Component - BEM block `community-astryx_component_chat_layout`.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The layout's: the dock's sides are padded 8, 12 or 16px and the frosted layer is 80, 100 or 120px tall; spacious also holds the transcript and the composer to 800px, the transcript with 16px at its sides. The rows follow list_density:.
- `list_density:` (symbol) - one of compact|balanced|spacious, default "balanced" - The rows' (the original's ChatMessageList density): compact spaces them 8px and pads them 8px by 12px, balanced 16px all round, spacious 24px. Pass the same density: to each chat message.
- `id:` (string) - required - The transcript's id: Poetry's message scroller, whose rows element is "<id>-messages", the Turbo Stream append target.
- `list_gap:` (any) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The gap between rows in spacing steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8 or 10) over list_density:'s; the rows' padding stays list_density:'s.
- `scroll_button:` (boolean) - default true - Renders the scroll-to-bottom pill in the dock; false leaves it out.
Slots: composer (The composer docked at the bottom over the frosted layer: the Astryx chat composer port.), empty_state (Shown, centred over the transcript, while it has no rows.).
- PART `astryx-component-chat-layout` - The shell: the transcript filling it and the dock over its bottom; a size container, with --astryx-component-chat-layout-dock set to the dock's height | states: data-density=compact|balanced|spacious (always); data-list-density=compact|balanced|spacious (always); data-list-gap (set with list_gap:, the step the rows are spaced by)
- PART `astryx-component-chat-layout-empty` - The empty state, centred over the transcript while it has no rows
- PART `astryx-component-chat-layout-dock` - The dock over the transcript's bottom: the pill, the frosted layer and the composer; it takes no pointer itself
- PART `astryx-component-chat-layout-blur` - The frosted layer: a 12px backdrop blur, faded in at its top
- PART `astryx-component-chat-layout-composer` - The composer's region, padded by density
- PART `astryx-component-chat-layout-composer-inner` - The composer's column, 800px at most when spacious
- WIRING root: `community--astryx-component-chat-layout` registers; actions pinned on poetry:message-scroller:pinned, refresh on poetry:message-scroller:mode/poetry:message-scroller:scrollable/turbo:morph-element
- WIRING scroller: `community--astryx-component-chat-layout` targets scroller
- WIRING dock: `community--astryx-component-chat-layout` targets dock
- WIRING pill: `community--astryx-component-chat-layout` targets button
- WIRING pill_button: `community--astryx-component-chat-layout` actions scrollToEnd
- RULE: Give the layout a height to fill (a panel with a height, or a flex column): it fills its parent, and the transcript scrolls inside it.
- RULE: Rows are poetry_message_scroller_item(id: message.id) holding the Astryx chat message port; append new ones with a Turbo Stream to "<id>-messages", as on poetry_message_scroller.
- RULE: density: is the layout's (dock, frosted layer, spacious's 800px column); list_density: is the rows' (balanced unless set, as the original's ChatMessageList): pass the same density to each chat message.
- RULE: The composer goes in with_composer (the Astryx chat composer port); with_empty_state shows while the transcript has no rows.
- RULE: Never wrap the layout in another scroll container: the transcript is the one that scrolls.
