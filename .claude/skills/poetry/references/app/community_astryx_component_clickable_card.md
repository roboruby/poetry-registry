# community_astryx_component_clickable_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_clickable_card (`astryx_component_clickable_card`)

Class: Community::AstryxComponentClickableCard::Component - BEM block `community-astryx_component_clickable_card`.
Content block REQUIRED (the card's content) - a blockless call raises.
- `cover_attributes:` (any) - default {} - Attributes for the card's control (a data-action, an aria-describedby).
- `disabled:` (boolean) - default false - Keeps the card's tab stop, marks it aria-disabled and does nothing when activated.
- `elevation:` (symbol) - one of none|low|med|high, default "none" - The resting shadow: none, low, med or high.
- `href:` (string) - The destination. With it the card is a link; without it, a button.
- `label:` (string) - required - The card's accessible name: what it opens or does.
- `padding:` (any) - default 4 - The padding step of the spacing scale: 0, 0.5, 1, 1.5, 2, 3, 4 (16px), 5, 6, 8 or 10.
- `target:` (string) - The link's target (_self by default, _blank for a new tab); only with href:.
- `variant:` (symbol) - one of default|transparent|muted|blue|cyan|gray|green|orange|pink|purple|red|teal|yellow, default "default" - The fill: default (bordered), transparent, muted or a palette tint.
- PART `astryx-component-clickable-card` - The wrapper around Poetry's card; carries the width, height and classes the host gives | states: data-disabled (present while the card is disabled); data-variant=default|transparent|muted|blue|cyan|gray|green|orange|pink|purple|red|teal|yellow (the card's fill)
- PART `astryx-component-clickable-card-cover` - The card's one control, an anchor or a button named by label:; its ::after covers the card. aria-disabled="true" while the card is disabled
- WIRING cover: `community--astryx-component-clickable-card` registers; actions press on click
- RULE: label: names the card for what it opens ("Settings"); it is required and is the one control's accessible name.
- RULE: href: makes the card a link; without it the card is a button that dispatches community--astryx-component-clickable-card:click.
- RULE: Width, height and maximum width are classes (w-80, h-40, max-w-full); the content goes in the block.
- RULE: Buttons and links in the content act on their own; never nest a second card-wide link.
