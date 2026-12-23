# community_astryx_component_token - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_token (`astryx_component_token`)

Class: Community::AstryxComponentToken::Component - BEM block `community-astryx_component_token`.
- `color:` (symbol) - one of default|red|orange|yellow|green|teal|cyan|blue|purple|pink|gray, default "default" - default, red, orange, yellow, green, teal, cyan, blue, purple, pink or gray.
- `description:` (string) - An accessible description, as aria-description on the token.
- `disabled:` (boolean) - default false - Half strength; blocks clicks, Enter and Space while its controls stay tab stops.
- `href:` (string) - Makes the token a link; a javascript:, vbscript: or data:text/html address links nowhere.
- `label:` (string) - required - The text in the token, and its accessible name (with label_hidden: too).
- `label_hidden:` (boolean) - default false - Hides the label from sight and keeps it for screen readers (an icon-only token).
- `removable:` (boolean) - default false - Adds the X button that dispatches the remove event and takes the token away.
- `size:` (symbol) - one of sm|md|lg, default "md" - The height: sm (20px), md (24px) or lg (28px).
Slots: icon (An icon before the label (a poetry_icon, drawn at 16px in the token's colour).), end_content (Content after the label and before the remove button: a count badge, a status dot.).
- PART `astryx-component-token` - The token: a <span>, or the <a> of a link with no remove button | states: data-color=default|red|orange|yellow|green|teal|cyan|blue|purple|pink|gray (always); data-size=sm|md|lg (always); data-disabled (set when disabled: is true); data-interactive (set when the token is a link or holds a control: it shows hover and press)
- PART `astryx-component-token-control` - The link or button around the label, its hit area the whole token
- PART `astryx-component-token-label` - The label, cut with an ellipsis
- PART `astryx-component-token-end` - The end content, cut with the label
- PART `astryx-component-token-remove` - The X button; aria-disabled when the token is disabled
- WIRING root: `community--astryx-component-token` (if wired?) registers; values label
- WIRING remove: `community--astryx-component-token` actions remove on click
- WIRING inert: `community--astryx-component-token` actions cancelClick on click, cancelKey on keydown
- RULE: Tokens show metadata (tags, filters, recipients); use poetry_button or poetry_link for actions and navigation.
- RULE: removable: true adds the X button; listen for community--astryx-component-token:remove (cancelable, detail { label }) to drop the value on the server.
- RULE: An action in data: { action: ... } or a commandfor: makes the token a button; href: makes it a link.
- RULE: color: is the token's own palette (default, red, orange, yellow, green, teal, cyan, blue, purple, pink, gray); keep two or three colours in a group.
