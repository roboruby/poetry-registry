# community_motion_primitives_text_effect - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_motion_primitives_text_effect (`motion_primitives_text_effect`)

Class: Community::MotionPrimitivesTextEffect::Component - BEM block `community-motion_primitives_text_effect`.
- `container_transition:` (any) - Merged into the container's visible transition, e.g. { staggerChildren: 0.1, delayChildren: 0.2 }.
- `delay:` (float) - default 0.0 - Seconds before the first piece starts.
- `per:` (symbol) - one of word|char|line, default "word" - How to split it: word, char or line.
- `preset:` (symbol) - one of fade|blur|fade_in_blur|scale|slide, default "fade" - The look pieces start from: fade, blur, fade_in_blur, scale or slide.
- `segment_transition:` (any) - Merged into each piece's transition, e.g. { type: "spring", bounce: 0.3 } or { duration: 0.6, ease: "easeOut" }.
- `segment_wrapper_class:` (string) - Wraps every segment in a span with these classes.
- `speed_reveal:` (float) - default 1.0 - Divides the step between pieces; higher reveals faster.
- `speed_segment:` (float) - default 1.0 - Divides each piece's 0.3 s; higher moves each piece faster.
- `tag:` (symbol) - one of article|div|h1|h2|h3|h4|h5|h6|li|p|section|span, default "p" - The element: article, div, h1 to h6, li, p, section or span.
- `text:` (string) - required - The text to animate, a plain string.
- `trigger:` (boolean) - default true - Whether the text shows; false renders it hidden, and a later change plays the way out or in.
- `variants:` (any) - The original's variants, { container: { hidden:, visible:, exit: }, item: { hidden:, visible:, exit: } }, in its keys (opacity, x, y, scale, rotateX, filter; a transition: in visible). Replaces the preset's.
- PART `motion-primitives-text-effect` - The text element; class: and other attributes land here | states: data-state=shown|leaving|hidden (always); data-variants (the controller plays the motion (variants: or a transition given)) | vars: --motion-primitives-text-effect-y (the pieces' starting vertical offset); --motion-primitives-text-effect-scale (the pieces' starting scale); --motion-primitives-text-effect-blur (the pieces' starting blur); --motion-primitives-text-effect-duration (how long each piece takes)
- PART `motion-primitives-text-effect-segment` - One animated piece: a line, a word, a space or a character | vars: --motion-primitives-text-effect-at (when this piece starts); --motion-primitives-text-effect-out (when this piece leaves)
- PART `motion-primitives-text-effect-wrapper` - A word (per: :char) or segment_wrapper_class span around a segment
- WIRING root: `community--motion-primitives-text-effect` registers; values shown, variants (if); actions command on command
- RULE: An entrance for text already on the page: the finished text renders on the server and reads the same without motion.
- RULE: Split by line only for text: with newlines in it; each line becomes one block.
- RULE: trigger: false renders it hidden. Flipping trigger: through a Turbo morph, or a button with commandfor: its id and command: "--toggle", "--show" or "--hide", plays the way out and the entrance.
- RULE: variants: { container:, item: } (each hidden:, visible:, exit:), container_transition: and segment_transition: take the original's motion values; any of them hands the motion to the controller.
