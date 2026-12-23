# community_astryx_component_selectable_card - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_astryx_component_selectable_card (`astryx_component_selectable_card`)

Class: Community::AstryxComponentSelectableCard::Component - BEM block `community-astryx_component_selectable_card`.
Content block REQUIRED (the card's content) - a blockless call raises.
- `detached:` (boolean) - default false - true takes the input out of the host's form (form=""), so it posts nothing; a card group sets it on a radio that must not post.
- `disabled:` (boolean) - default false - Keeps the tab stop, marks the input aria-disabled, ignores clicks, Space and Enter.
- `elevation:` (symbol) - one of none|low|med|high, default "none" - The resting shadow: none, low, med or high; the ring composes on top.
- `label:` (string) - required - The input's accessible name: the option the card stands for.
- `name:` (string) - The input's name, posted with the host's form; share "addons[]" for several choices.
- `padding:` (any) - default 4 - The padding step of the spacing scale: 0, 0.5, 1, 1.5, 2, 3, 4 (16px), 5, 6, 8 or 10.
- `selected:` (boolean) - default false - Renders the card selected (the input checked).
- `type:` (symbol) - one of checkbox|radio, default "checkbox" - checkbox (toggles) or radio (one choice of the cards sharing its name; never deselects itself).
- `value:` (string) - The input's value, posted under name: and carried by the change event.
- `variant:` (symbol) - default "default" - The fill: default (bordered), transparent, muted, a palette tint, or a theme's own.
- PART `astryx-component-selectable-card` - The wrapper around Poetry's card; carries the width, height and classes the host gives | states: data-disabled (present while the card is disabled); data-type=checkbox|radio (the input's type); data-variant=default|transparent|muted|blue|cyan|gray|green|orange|pink|purple|red|teal|yellow (the card's fill (or a theme's own variant)) | vars: --selectable-card-ring-color (The selection ring of a theme's own variant (the accent by default); the built-in variants ring in their own colours)
- PART `astryx-component-selectable-card-input` - The card's checkbox or radio, named by label:, laid transparent over the card; aria-disabled="true" while the card is disabled
- WIRING input: `community--astryx-component-selectable-card` registers; actions press on click, key on keydown, changed on change
- RULE: label: names the option the card stands for ("Daily backups"); it is required and is the input's accessible name.
- RULE: For several choices give each card the same name: ("addons[]") and its own value:; for one choice pass type: :radio.
- RULE: Width, height and maximum width are classes (w-45, h-40, max-w-full); the content goes in the block.
- RULE: Buttons and links in the content act on their own and never toggle the card.
