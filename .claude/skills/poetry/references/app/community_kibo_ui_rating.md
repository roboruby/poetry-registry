# community_kibo_ui_rating - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_kibo_ui_rating (`kibo_ui_rating`)

Class: Community::KiboUiRating::Component - BEM block `community-kibo_ui_rating`.
- `icon:` (symbol) - default "star", format: icon-name - The icon drawn for each star, by its name in the icon set.
- `label:` (string) - The group's accessible name; "Rating" when blank.
- `max:` (integer) - default 5 - The number of stars.
- `name:` (string) - The form parameter a hidden input submits the value as.
- `read_only:` (boolean) - default false - Shows the rating and takes no hover, click or key.
- `size:` (integer) - default 20 - Each icon's width and height, in pixels.
- `star_class:` (string) - Classes for every star, such as a text colour the icon is drawn and filled in.
- `value:` (integer) - default 0 - The rating: how many stars are filled, 0 for none chosen yet.
- PART `kibo-ui-rating` - The radiogroup holding the stars | states: data-read-only (set when read_only (aria-readonly="true" beside it))
- PART `kibo-ui-rating-star` - One star: a radio button around the icon | states: data-filled (set while the star is within the value, or within the hovered or focused star)
- PART `kibo-ui-rating-input` - The hidden input that carries the value for a form, with name:
- WIRING root: `community--kibo-ui-rating` registers; values value, read_only (if read_only); actions leave on mouseleave
- WIRING star: `community--kibo-ui-rating` actions pick on click, hover on mouseenter, focusStar on focus, blurStar on blur, navigate on keydown; targets star
- WIRING input: `community--kibo-ui-rating` targets input
- RULE: value: is the rating the server renders (0 is none chosen yet); max: is the number of stars.
- RULE: Give it name: inside a form and the chosen value submits from a hidden input.
- RULE: Listen for community--kibo-ui-rating:change (detail { value }) to act on a person's pick; a field on the page with data-kibo-ui-rating-for: the rating's id sets it and follows it.
- RULE: star_class: colours the stars (text-warning, text-primary); the default is the text colour.
