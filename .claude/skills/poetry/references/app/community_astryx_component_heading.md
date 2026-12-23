# community_astryx_component_heading - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_heading (`astryx_component_heading`)

Class: Community::AstryxComponentHeading::Component - BEM block `community-astryx_component_heading`.
Content block REQUIRED (the text) - a blockless call raises.
- `accessibility_level:` (integer) - The outline level, 1 to 6, written as aria-level when it differs from level.
- `as:` (symbol) - default "span" - The element: span, p, div, label, h1, h2 or h3.
- `capsize:` (boolean) - default false - Trims the box to the cap height and baseline (text-box-trim); renders a block.
- `color:` (symbol) - one of primary|secondary|disabled|placeholder|accent|inherit - The colour role (primary, secondary, disabled, placeholder, accent, inherit); secondary for supporting, primary otherwise.
- `display:` (symbol) - one of inline|block, default "block" - block (the default) or inline; block whenever max_lines or capsize is set.
- `justify:` (symbol) - one of start|center|end, default "start" - Alignment: start, center or end.
- `level:` (integer) - default 2 - The heading level, 1 to 6: the element (h1-h6) and the size and weight from the scale; anything else renders level 2.
- `max_lines:` (integer) - default 0 - Clamps to this many lines (1 to 10) with an ellipsis; 0 never clamps.
- `size:` (symbol) - one of 4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl - A size of the scale over the type's (4xs, 3xs, 2xs, xsm, sm, base, lg, xl, 2xl, 3xl, 4xl); leading and weight stay the type's.
- `strikethrough:` (boolean) - default false - Draws a line through the text.
- `tabular_numbers:` (boolean) - default false - Equal-width digits, for columns of numbers.
- `text_wrap:` (symbol) - one of wrap|nowrap|balance|pretty - text-wrap: wrap, nowrap, balance or pretty.
- `truncate_tooltip:` (any) - one of true|false|above|below|start|end, default true - The full-text tooltip of a clamped text: true (above), false (none), or :above, :below, :start, :end.
- `type:` (symbol) - one of body|display_1|display_2|display_3, default "body" - body (the level's own size and weight) or a display size: display_1, display_2, display_3.
- `weight:` (symbol) - one of normal|medium|semibold|bold - A weight over the type's: normal, medium, semibold, bold.
- `word_break:` (symbol) - one of break_word|break_all - How a clamped text breaks a long word: break_word (the default) or break_all.
- PART `astryx-component-heading` - The heading element. Clamped with its tooltip on, it is the tooltip's trigger: its slot is tooltip-trigger, its id the tooltip's, and it sits in the tooltip's display: contents wrapper | states: data-level=1|2|3|4|5|6 (always - the level the element and scale come from); data-type=display-1|display-2|display-3 (set for a display type)
- WIRING clamp: `community--astryx-component-text` registers; actions pointerMove on pointermove, pointerLeave on pointerleave, focusIn on focusin, focusOut on focusout
- RULE: level: 1-6 picks the h1-h6 element and the type scale; pass it on every heading (without a valid level it is an h2).
- RULE: accessibility_level: writes aria-level only when it differs from level; use it when the outline differs from the look.
- RULE: type: display_1, display_2 or display_3 takes the display scale and keeps the element by level; weight: wins over a level's or a type's weight.
- RULE: max_lines: clamps with an ellipsis and shows the full text in a tooltip only while it is cut; give a clamped heading in a flex row min-w-0.
