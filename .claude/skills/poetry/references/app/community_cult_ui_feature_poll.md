# community_cult_ui_feature_poll - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_feature_poll (`cult_ui_feature_poll`)

Class: Community::CultUiFeaturePoll::Component - BEM block `community-cult_ui_feature_poll`.
Slot REQUIRED: with_option (at least one option) - a call without it raises.
- `description:` (string) - A muted line under the title.
- `disabled:` (boolean) - default false - Locks every option.
- `footer:` (boolean) - default false - A footer with the vote count, and "You voted" after the vote.
- `form_method:` (string) - default "post" - The form's method, with url:.
- `label:` (string) - The option list's accessible name; the title when left out.
- `max:` (integer) - With multiple:, how many may be chosen; the rest are disabled at that count.
- `multiple:` (boolean) - default false - Lets a person choose several options; square indicators.
- `name:` (string) - default "feature" - The field the chosen value posts as (name[] with multiple:).
- `progress:` (boolean) - default false - With the results, a small progress track on each row.
- `show_results:` (boolean) - default false - Shows each option's percentage and bar at once; without it they appear once voted.
- `submit:` (string) - The submit button's words; no button when left out.
- `title:` (string) - The poll's heading; leave it out where a card's title names the poll.
- `title_tag:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h3" - The title's heading element.
- `url:` (string) - Where the vote posts: the poll becomes a form and the submit button submits it.
- `value:` (any) - The value (or, with multiple:, the values) chosen on load.
- `voted:` (boolean) - default false - Renders the poll already voted: options locked, results shown.
- `votes:` (any) - default {} - Vote counts by option value, for the results.
Slots: options (One choice: value: (what the poll selects), label:, description: (a muted line under it), disabled: (never selectable); the block is a leading mark; class: lands on the option.; many; with_option yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-feature-poll` - The poll's column: header, options, footer and submit | states: data-multiple (present with multiple:); data-voted (present once the person has voted); data-results (present while the results show (show_results: or voted))
- PART `cult-ui-feature-poll-header` - The title and description
- PART `cult-ui-feature-poll-title` - The heading (title_tag:)
- PART `cult-ui-feature-poll-description` - The muted line under the title
- PART `cult-ui-feature-poll-options` - The role=listbox column of options; arrow keys move between them
- PART `cult-ui-feature-poll-option` - One role=option button | states: data-state=idle|selected|voted (always); data-selected (present while chosen (aria-selected follows)); data-disabled (present while it cannot be chosen) | vars: --cult-ui-feature-poll-percentage (its share of the votes, the bar's and the track's width)
- PART `cult-ui-feature-poll-progress` - The bar behind the option, its width the option's share while the results show
- PART `cult-ui-feature-poll-indicator` - The round (square with multiple:) mark that fills and checks while chosen
- PART `cult-ui-feature-poll-label` - The option's words
- PART `cult-ui-feature-poll-option-description` - The muted line under the option's words
- PART `cult-ui-feature-poll-percentage` - The option's share of the votes, hidden until the results show
- PART `cult-ui-feature-poll-track` - The small track beside the percentage (progress:), hidden until the results show
- PART `cult-ui-feature-poll-track-fill` - The fill inside the track, its width the option's share
- PART `cult-ui-feature-poll-footer` - The total votes and, once voted, "You voted" (footer:)
- PART `cult-ui-feature-poll-confirmation` - "You voted" and its check, hidden until the person has voted
- PART `cult-ui-feature-poll-submit` - The row holding the submit button, gone once voted
- PART `cult-ui-feature-poll-inputs` - The hidden fields a url: form posts
- WIRING root: `community--cult-ui-feature-poll` registers; values value, multiple, max (if), voted, results, disabled, name (if), submit_label (if), counted_label (if)
- WIRING options: `poetry--core--roving-focus` registers; values orientation, manage_tabindex, loop; actions keydown on keydown
- WIRING option: `community--cult-ui-feature-poll` actions select on click; targets option
- WIRING percentage: `community--cult-ui-feature-poll` targets percentage
- WIRING track: `community--cult-ui-feature-poll` targets track
- WIRING confirmation: `community--cult-ui-feature-poll` targets confirmation
- WIRING submit: `community--cult-ui-feature-poll` actions vote on click; targets submit
- WIRING inputs: `community--cult-ui-feature-poll` targets inputs
- BEHAVIOR roving_focus (on options) - Arrow, Home and End keys move focus across the group's items.
- RULE: Options via with_option(value:, label:, description:, disabled:) with an optional block for a leading mark; value: is what the poll selects and posts.
- RULE: votes: is a Hash of option value => count; the server renders each option's percentage of the total. show_results: shows the percentages and bars at once (progress: adds a small track); without it they appear once the person votes. footer: adds the vote count, and "You voted" after the vote.
- RULE: submit: renders a full-width submit button, disabled until something is chosen; with multiple: it reads "<submit> (n selected)". max: disables the options not chosen once that many are.
- RULE: Record the vote with url: (a form that posts name: (single) or name[] (multiple)), or listen for community--cult-ui-feature-poll:vote (detail.value); :change fires on every selection.
