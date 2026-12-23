# community_astryx_component_link - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_link (`astryx_component_link`)

Class: Community::AstryxComponentLink::Component - BEM block `community-astryx_component_link`.
Content block REQUIRED (the link's text) - a blockless call raises.
- `color:` (symbol) - one of accent|primary|secondary|disabled|placeholder|inherit, default "accent" - The colour role: accent (the theme's primary), primary, secondary, disabled, placeholder or inherit.
- `disabled:` (boolean) - default false - Drops the href (and target and rel), cancels clicks, Enter and Space, keeps a tab stop, and shows it at half strength.
- `display:` (symbol) - one of inline|block, default "inline" - The text's display: inline or block.
- `external:` (boolean) - default false - Opens a new tab (target="_blank", rel noopener noreferrer) with the external-link icon and a hidden new-tab note.
- `href:` (string) - The destination. Without one it renders a <button type="button"> styled as a link.
- `label:` (string) - An accessible name for a link whose content does not name it (an icon).
- `max_lines:` (integer) - default 0 - Clamps the text to this many lines (1 to 10) with an ellipsis, and the full text shows in a tooltip while it is cut.
- `new_tab_label:` (string) - The hidden text after an external link; "(opens in new tab)", translated, when blank.
- `rel:` (string) - The link's rel; a _blank target adds noopener and noreferrer to it.
- `size:` (symbol) - one of 4xs|3xs|2xs|xsm|sm|base|lg|xl|2xl|3xl|4xl - A size of the Text item's scale over the type's.
- `standalone:` (boolean) - default false - Sets the body size (14/20) on the link, for a link outside running text.
- `target:` (string) - Where to open the link; external: true makes it _blank, and _blank adds noopener noreferrer to rel.
- `tooltip:` (string) - Plain text shown in Poetry's tooltip above the link on hover and on keyboard focus.
- `type:` (symbol) - one of body|large|label|supporting|code|display_1|display_2|display_3|inherit, default "body" - The text's semantic type, from the Text item's scale; :inherit takes the surrounding text's.
- `underline:` (boolean) - default false - Underlines it at rest; otherwise only hover underlines it.
- `weight:` (symbol) - one of normal|medium|semibold|bold - A weight over the type's: normal, medium, semibold, bold.
- PART `astryx-component-link` - The link: Poetry's <a>, a disabled <a> with no href, or a <button>; disabled, it carries aria-disabled="true". With a tooltip it is the tooltip's trigger (slot tooltip-trigger) inside the tooltip's display: contents wrapper | states: data-color=accent|primary|secondary|disabled|placeholder|inherit (always - the colour role); data-underline (set when underline: is true); data-standalone (set when standalone: is true); data-truncating (set when max_lines: clamps the text)
- WIRING disabled: `community--astryx-component-link` registers; actions cancelClick on click, cancelKey on keydown
- RULE: Pass href: for navigation; without one it renders a <button type="button"> styled as a link, for an action wired to its click.
- RULE: external: true opens a new tab with the safe rel, the external-link icon and a hidden "(opens in new tab)"; never hand-write target="_blank".
- RULE: Inside other text pass type: :inherit so the link takes that text's size; standalone: true sets the body size on a link outside text.
- RULE: tooltip: wraps the link in Poetry's tooltip, whose root is a div: a link with a tooltip cannot sit inside a <p>.
