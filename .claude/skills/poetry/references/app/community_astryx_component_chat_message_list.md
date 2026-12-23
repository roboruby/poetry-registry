# community_astryx_component_chat_message_list - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_chat_message_list (`astryx_component_chat_message_list`)

Class: Community::AstryxComponentChatMessageList::Component - BEM block `community-astryx_component_chat_message_list`.
- `align:` (symbol) - one of bottom|top, default "bottom" - Where a short list rests: bottom (above a composer) or top. A full list scrolls the same.
- `density:` (symbol) - one of compact|balanced|spacious, default "balanced" - compact spaces the rows 8px and pads them 8px by 12px; balanced 16px all round; spacious 24px. list.message passes it to each message.
- `frame:` (string) - Answers an older frame's request: renders only <turbo-frame id=frame> with the next older frame and the rows. Pass turbo_frame_request_id.
- `gap:` (any) - one of 0|0.5|1|1.5|2|3|4|5|6|8|10 - The gap between rows in spacing steps (0, 0.5, 1, 1.5, 2, 3, 4, 5, 6, 8 or 10) over the density's; the padding stays the density's.
- `loading_older:` (boolean) - default false - Shows the spinner at the top with no frame: older rows on their way by another route.
- `older_url:` (string) - Where older rows come from: a lazy Turbo frame at the top of the rows, with a spinner, fetches it once it scrolls into view.
- `streaming:` (boolean) - default false - Marks the log aria-busy while a reply streams in.
Slots: empty_state (Shown centred in the list while it has no rows.).
- PART `astryx-component-chat-message-list` - The log: role=log, aria-live=polite, a tab stop, aria-busy while streaming, scrolling its column when it has a height | states: data-density=compact|balanced|spacious (always); data-align=bottom|top (always); data-gap (set with gap:, the step the rows are spaced by)
- PART `astryx-component-chat-message-list-column` - The rows' column, padded and spaced by density; "<id>-messages" when the list has an id
- PART `astryx-component-chat-message-list-older` - The lazy Turbo frame above the rows, holding the spinner until its answer takes its place
- PART `astryx-component-chat-message-list-loading` - The row holding the centred spinner
- PART `astryx-component-chat-message-list-empty` - The empty state, centred in the list
- RULE: Render each row with list.message(sender:, ...) so it takes the list's density; other rows (a date divider) go in as they are.
- RULE: Give the list a height (class: "h-96", or a flex column with a height) for the rows to rest at the bottom and scroll; inside the Astryx chat layout port the rows go straight in, with no list.
- RULE: older_url: loads older rows through a lazy Turbo frame; answer its request with frame: turbo_frame_request_id and the next older_url:.
- RULE: streaming: true while a reply streams in; with_empty_state shows while there are no rows.
