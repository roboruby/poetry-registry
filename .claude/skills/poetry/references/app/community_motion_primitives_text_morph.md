# community_motion_primitives_text_morph - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_morph (`motion_primitives_text_morph`)

Class: Community::MotionPrimitivesTextMorph::Component - BEM block `community-motion_primitives_text_morph`.
- `as:` (symbol) - one of div|h1|h2|h3|h4|h5|h6|li|p|span, default "p" - The element: div, h1 to h6, li, p or span.
- `control:` (string) - The id of a text field whose value it follows, or of a button that steps through texts:.
- `text:` (string) - required - The text shown.
- `texts:` (any) - Texts a press of the control: button steps through in turn.
- PART `motion-primitives-text-morph` - The text element
- PART `motion-primitives-text-morph-reader` - The whole text for screen readers, visually hidden
- PART `motion-primitives-text-morph-char` - One letter's box, keyed by data-char (the letter, lowercased, and its count)
- WIRING root: `community--motion-primitives-text-morph` registers; values text, texts, control
- RULE: text: is the real text, rendered by the server and read whole by screen readers; the letters are decoration.
- RULE: Inside a button or other inline content use as: :span. Change the text with a Turbo morph, the text value attribute, or control: (the id of a text field to follow, or of a button that steps through texts:).
