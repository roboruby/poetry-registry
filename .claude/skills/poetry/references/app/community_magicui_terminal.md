# community_magicui_terminal - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_terminal (`magicui_terminal`)

Class: Community::MagicuiTerminal::Component - BEM block `community-magicui_terminal`.
- `animate:` (boolean) - default true - false shows the finished session with no motion.
- `sequence:` (boolean) - default true - Plays the lines one after another; false plays each on its own delay.
- `start_on_view:` (boolean) - default true - Waits for the terminal to scroll into view before the sequence starts.
Slots: typing_animations (A line typed out a character at a time: the text (plain), duration: (ms per character, 60), delay: (ms, outside a sequence), start_on_view: (true), as: (span) and class:.; many), animated_spans (A block that fades in from just above: delay: (ms, outside a sequence), start_on_view: (false) and class:; the block is its content.; many; with_animated_span yields NOTHING to the block - no |param|, write content directly).
- PART `magicui-terminal` - The window: a rounded, bordered panel at most 32rem wide and 25rem tall
- PART `magicui-terminal-header` - The bar with the three window dots, over a rule
- PART `magicui-terminal-dot` - One window dot (destructive, warning, success)
- PART `magicui-terminal-body` - The pre the session sits in
- PART `magicui-terminal-code` - The grid of lines
- PART `magicui-terminal-typing` - A typing line | states: data-waiting (the line has not started yet); data-typing (the line is typing)
- PART `magicui-terminal-typing-display` - The aria-hidden copy of a typing line that types
- PART `magicui-terminal-span` - An animated line | states: data-waiting (the line is hidden above its place until it starts)
- WIRING root: `community--magicui-terminal` (if animate) registers; values sequence, start_on_view
- WIRING typing: `community--magicui-terminal` (if animate) targets item
- WIRING span: `community--magicui-terminal` (if animate) targets item
- RULE: Lines play in the order they are declared: with_typing_animation(text) types a plain-text line; with_animated_span { ... } fades in a block (markup allowed).
- RULE: In a sequence (the default) each line starts when the one before it ends and delay: is ignored; sequence: false lets each line keep its own delay: and start_on_view:.
- RULE: Colour a line with a token class (text-success, text-info, text-muted-foreground), never a raw palette class.
