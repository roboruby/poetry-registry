# community_magicui_typing_animation - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_typing_animation (`magicui_typing_animation`)

Class: Community::MagicuiTypingAnimation::Component - BEM block `community-magicui_typing_animation`.
- `as:` (symbol) - one of article|div|h1|h2|h3|h4|h5|h6|li|p|section|span, default "span" - The element: span, div, p, h1 to h6, li, article or section.
- `blink_cursor:` (boolean) - default true - Blink the cursor.
- `cursor_style:` (symbol) - one of line|block|underscore, default "line" - The cursor: line, block or underscore.
- `delay:` (integer) - default 0 - Milliseconds before the first character.
- `delete_speed:` (integer) - Milliseconds per deleted character; half the typing speed when blank.
- `duration:` (integer) - default 100 - Milliseconds per typed character.
- `loop:` (boolean) - default false - Cycle through the words forever.
- `pause_delay:` (integer) - default 1000 - Milliseconds a finished word stays before it is deleted.
- `show_cursor:` (boolean) - default true - Show the cursor while typing.
- `start_on_view:` (boolean) - default true - Wait until 30% of the text is on screen.
- `text:` (string) - The text to type.
- `type_speed:` (integer) - Milliseconds per typed character; overrides duration:.
- `words:` (any) - A list of words to type, delete and replace in turn.
- PART `magicui-typing-animation` - The text element
- PART `magicui-typing-animation-text` - The typed text, aria-hidden; a visually hidden copy carries the whole text
- PART `magicui-typing-animation-cursor` - The cursor
- WIRING root: `community--magicui-typing-animation` registers; values words, type_speed, delete_speed, delay, pause_delay, loop, start_on_view
- WIRING text: `community--magicui-typing-animation` targets text
- WIRING cursor: `community--magicui-typing-animation` targets cursor
- RULE: text: types one string; words: types each word in turn (it overrides text:). The finished text is server-rendered.
- RULE: Times are milliseconds: duration: (or type_speed:) per character, delete_speed: defaults to half of that, pause_delay: between words, delay: before starting.
