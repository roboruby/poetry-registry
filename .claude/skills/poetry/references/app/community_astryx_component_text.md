# community_astryx_component_text - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_text (`astryx_component_text`)

Class: Community::AstryxComponentText::Component - BEM block `community-astryx_component_text`.
Content block REQUIRED (the text) - a blockless call raises.
- `as:` (symbol) - one of span|p|div|label|h1|h2|h3, default "span" - The element: span, p, div, label, h1, h2 or h3.
- `capsize:` (boolean) - default false - Trims the box to the cap height and baseline (text-box-trim); renders a block.
- `color:` (symbol) - one of primary|secondary|disabled|placeholder|accent|inherit - The colour role (primary, secondary, disabled, placeholder, accent, inherit); secondary for supporting, primary otherwise.
- `display:` (symbol) - one of inline|block, default "inline" - inline or block; block whenever max_lines or capsize is set.
- `justify:` (symbol) - one of start|center|end, default "start" - Alignment: start, center or end.
- `max_lines:` (integer) - default 0 - Clamps to this many lines (1 to 10) with an ellipsis; 0 never clamps.
- `size:` (symbol) - one of 4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl - A size of the scale over the type's (4xs, 3xs, 2xs, xsm, sm, base, lg, xl, 2xl, 3xl, 4xl); leading and weight stay the type's.
- `strikethrough:` (boolean) - default false - Draws a line through the text.
- `tabular_numbers:` (boolean) - default false - Equal-width digits, for columns of numbers.
- `text_wrap:` (symbol) - one of wrap|nowrap|balance|pretty - text-wrap: wrap, nowrap, balance or pretty.
- `truncate_tooltip:` (any) - one of true|false|above|below|start|end, default true - The full-text tooltip of a clamped text: true (above), false (none), or :above, :below, :start, :end.
- `type:` (symbol) - one of body|large|label|supporting|code|display_1|display_2|display_3|inherit, default "body" - The semantic type: size, leading and weight from the type scale.
- `weight:` (symbol) - one of normal|medium|semibold|bold - A weight over the type's: normal, medium, semibold, bold.
- `word_break:` (symbol) - one of break_word|break_all - How a clamped text breaks a long word: break_word (the default) or break_all.
- PART `astryx-component-text` - The text element. Clamped with its tooltip on, it is the tooltip's trigger: its slot is tooltip-trigger, its id the tooltip's, and it sits in the tooltip's display: contents wrapper | states: data-type=body|large|label|supporting|code|display-1|display-2|display-3|inherit (always - the type); data-size=4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl (set when size: is); data-color=primary|secondary|disabled|placeholder|accent|inherit (always - the colour role); data-weight=normal|medium|semibold|bold (set when weight: is); data-display=inline|block (set when it does not clamp); data-max-lines (set when it clamps: the line count); data-word-break=break-word|break-all (set when it clamps); data-text-wrap=wrap|nowrap|balance|pretty (set when text_wrap: is); data-justify=center|end (set when not start); data-capsize (set when capsize: is true); data-strikethrough (set when strikethrough: is true); data-tabular-numbers (set when tabular_numbers: is true)
- WIRING clamp: `community--astryx-component-text` registers; actions pointerMove on pointermove, pointerLeave on pointerleave, focusIn on focusin, focusOut on focusout
- RULE: Pick a semantic type: (body, large, label, supporting, code, display_1-3) before size: or weight:; the type sets size, leading and weight.
- RULE: color: defaults to secondary for supporting and primary otherwise; accent is the theme's primary.
- RULE: max_lines: clamps with an ellipsis and shows the full text in a tooltip only when it is cut; give a clamped text in a flex row min-w-0.
- RULE: as: picks the element (span, p, div, label, h1-h3); a clamped text with its tooltip sits in a display: contents div, so never inside a <p>.
