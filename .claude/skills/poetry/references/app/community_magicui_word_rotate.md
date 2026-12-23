# community_magicui_word_rotate - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_magicui_word_rotate (`magicui_word_rotate`)

Class: Community::MagicuiWordRotate::Component - BEM block `community-magicui_word_rotate`.
- `duration:` (integer) - default 2500 - Milliseconds each word shows.
- `heading_class:` (string) - default "" - Classes for the heading, e.g. its size and weight.
- `motion_props:` (any) - default {} - The original's motionProps: { initial:, animate:, exit:, transition: }. A state given no value for a property rests at no offset, full size and opacity 1; without motion_props: the turn is the original's.
- `words:` (list) - required - The words, the first one first (at least two).
- PART `magicui-word-rotate` - The clipped wrapper; motion_props: rides here as custom properties | vars: --magicui-word-rotate-initial-* (where a word waits: -opacity, -translate, -scale, -rotate, -filter (the original's: faded, 50 px above)); --magicui-word-rotate-animate-* (where the word showing rests (the original's: in place)); --magicui-word-rotate-exit-* (where the word leaving goes (the original's: faded, 50 px below)); --magicui-word-rotate-duration (each half of the turn (0.25s)); --magicui-word-rotate-ease (its curve (ease-out)); --magicui-word-rotate-delay (the wait before each half (0s))
- PART `magicui-word-rotate-heading` - The heading holding the rotating word
- RULE: The first word is what renders and what a screen reader hears; order the words so the page reads right with only it.
- RULE: It rotates forever, so use it as decoration on a heading, never for content a reader must catch.
- RULE: motion_props: takes initial:, animate:, exit: (opacity:, x:, y:, scale:, rotate:, filter:) and transition: (duration: and delay: in seconds, ease:), as the original's motionProps; numbers for x: and y: are pixels, for rotate: degrees.
