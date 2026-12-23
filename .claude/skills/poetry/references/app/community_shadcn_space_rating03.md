# community_shadcn_space_rating03 - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_shadcn_space_rating03 (`shadcn_space_rating_03`)

Class: Community::ShadcnSpaceRating03::Component - BEM block `community-shadcn_space_rating03`.
- `disabled:` (boolean) - default false - Shows the scale dimmed and submits nothing.
- `high_label:` (string) - default "Extremely easy" - What the high end means.
- `legend:` (string) - required - The question the scale answers.
- `low_label:` (string) - default "Extremely difficult" - What the low end means.
- `max:` (integer) - default 10 - The top of the scale; it starts at 0.
- `name:` (string) - required - The form parameter the chosen number submits as.
- `required:` (boolean) - default false - The form will not submit without a choice.
- `value:` (integer) - The number already chosen, if any.
- PART `shadcn-space-rating03` - The fieldset around the question and the scale | states: data-disabled (when disabled)
- PART `shadcn-space-rating03-legend` - The question
- PART `shadcn-space-rating03-ends` - The labels for the low and high ends
- PART `shadcn-space-rating03-options` - The row of numbered radio buttons
- RULE: legend: is the question; it names the group for screen readers and shows above the scale.
- RULE: name: is the form parameter; the chosen number submits with the form.
