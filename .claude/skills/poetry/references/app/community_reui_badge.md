# community_reui_badge - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_badge (`reui_badge`)

Class: Community::ReuiBadge::Component - BEM block `community-reui_badge`.
Content block REQUIRED (the visible badge text) - a blockless call raises.
- `radius:` (symbol) - one of default|full, default "default", required - default is the theme's small corner; full is a pill, round at one character.
- `size:` (symbol) - one of xs|sm|default|lg|xl, default "default", required - The height: xs 16px, sm 18px, default 20px, lg 22px, xl 24px, with padding and type to match.
- `variant:` (symbol) - one of default|secondary|outline|info|success|warning|destructive|invert|primary_light|warning_light|success_light|info_light|destructive_light|invert_light|primary_outline|warning_outline|success_outline|info_outline|destructive_outline|invert_outline, default "default", required - The fill. default, secondary, outline, info, success, warning, destructive and invert are solid; the _light set is a tint with a faint border and deep text; the _outline set is the page's background with a border and coloured text.
- `href:` (string) - Renders the badge as a real link that takes focus and shows the ring.
- PART `reui-badge` - The badge itself: a span, or a link with href: | states: data-variant=default|secondary|outline|info|success|warning|destructive|invert|primary_light|warning_light|success_light|info_light|destructive_light|invert_light|primary_outline|warning_outline|success_outline|info_outline|destructive_outline|invert_outline (always - variant:); data-size=xs|sm|default|lg|xl (always - size:); data-radius=default|full (always - radius:)
- RULE: The text is the content block: reui_badge(variant: :success_light) { "Paid" }. An icon before or after it is a poetry_icon in the same block, sized 12px by the badge unless it carries a size- class.
- RULE: Pick the variant by intent: destructive, success, warning and info name a state; the _light tints suit a table column of statuses, the _outline set a quiet label on a busy surface.
- RULE: href: renders the badge as a real link; without it the badge is a label and takes no focus. A button inside it (a remove control) is a poetry_button with label:.
