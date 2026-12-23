# community_reui_rating - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_reui_rating (`reui_rating`)

Class: Community::ReuiRating::Component - BEM block `community-reui_rating`.
- `size:` (symbol) - one of sm|default|lg, default "default" - sm, default or lg: stars of 16, 20 or 24px, and the value's text.
- `color:` (string) - default "oklch(0.852 0.199 91.936)" - The filled stars' colour: any CSS colour, a theme token included.
- `editable:` (boolean) - default false - Makes the stars radios a person sets by click or arrow keys.
- `label:` (string) - The accessible name: the group's when editable ("Rating"), else the picture's ("4.5 out of 5 stars").
- `max_rating:` (integer) - default 5 - The number of stars.
- `name:` (string) - The form parameter a hidden input submits the value as.
- `show_value:` (boolean) - default false - Prints the rating beside the stars, with one decimal.
- `value:` (float) - default 0 - The rating: how many stars are filled, a decimal filling part of a star.
- `value_class:` (string) - Classes for the printed value (the original's starClassName).
- PART `reui-rating` - The root: a picture of the rating, or a radiogroup when editable | states: data-size=sm|default|lg (always); data-editable (set when editable)
- PART `reui-rating-stars` - The row of stars
- PART `reui-rating-star` - One star: a radio button when editable | states: data-filled (set while the star is wholly within the shown rating)
- PART `reui-rating-star-empty` - The star's outline, in the muted colour
- PART `reui-rating-star-fill` - The svg that clips the filled star to the star's share of the rating (its width attribute)
- PART `reui-rating-star-filled` - The filled star, in color:
- PART `reui-rating-value` - The printed rating, with show_value:
- PART `reui-rating-input` - The hidden input that carries the value for a form, with name:
- WIRING root (if editable): `community--reui-rating` registers; values value
- WIRING star (if editable): `community--reui-rating` actions pick on click, hover on mouseenter, leave on mouseleave, navigate on keydown; targets star
- WIRING star_fill (if editable): `community--reui-rating` targets fill
- WIRING value (if editable): `community--reui-rating` targets readout
- WIRING input (if editable): `community--reui-rating` targets input
- RULE: value: is the rating, a decimal included (3.5 fills half the fourth star); max_rating: is the number of stars.
- RULE: Read-only by default; editable: true makes the stars radios a click or the arrow keys set.
- RULE: Listen for community--reui-rating:change (detail { value }) to act on a person's pick; inside a form give it name: and the value submits from a hidden input.
- RULE: color: is the filled stars' colour, any CSS colour (var(--warning)); the original's yellow by default.
