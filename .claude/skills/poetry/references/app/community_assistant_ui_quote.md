# community_assistant_ui_quote - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_assistant_ui_quote (`assistant_ui_quote`)

Class: Community::AssistantUiQuote::Component - BEM block `community-assistant_ui_quote`.
- `label:` (string) - default "Quote" - The toolbar button's label.
- `piece:` (symbol) - one of block|toolbar|composer, default "block" - block (a message's quote), toolbar (the selection toolbar) or composer (the composer's preview).
- `quote:` (any) - The quote, {text:, message_id:}; nil hides the composer preview.
- `scope:` (string) - A CSS selector for the thread the toolbar watches; by default the toolbar's parent element.
- PART `assistant-ui-quote` - The piece's root | states: data-piece=block|toolbar|composer (always)
- PART `assistant-ui-quote-icon` - The quote glyph
- PART `assistant-ui-quote-text` - The quoted text
- PART `assistant-ui-quote-button` - The toolbar's Quote button
- PART `assistant-ui-quote-dismiss` - The composer preview's dismiss button
- RULE: quote: is {text:, message_id:} (string keys work too). piece: :block renders it in a user message; piece: :composer goes inside the composer form and posts quote[text] and quote[message_id], hidden while quote: is nil.
- RULE: piece: :toolbar goes inside the thread container, beside messages whose roots carry id message_<id> and data-role; it shows over a selection inside one message and dispatches assistant-ui-quote:set on window.
