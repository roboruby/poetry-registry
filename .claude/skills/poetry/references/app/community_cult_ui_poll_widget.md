# community_cult_ui_poll_widget - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_poll_widget (`cult_ui_poll_widget`)

Class: Community::CultUiPollWidget::Component - BEM block `community-cult_ui_poll_widget`.
Slot REQUIRED: with_option (at least one option) - a call without it raises.
- `auto_collapse_delay:` (integer) - default 2500 - How long the results show before the thank-you, in ms; 0 shows it at once.
- `description:` (string) - A muted line under the question.
- `disabled:` (boolean) - default false - Locks every option and the submit button.
- `form_method:` (string) - default "post" - The form's method, with url:.
- `label:` (string) - The option list's accessible name; the question when left out.
- `loading_text:` (string) - default "Submitting..." - The submit button's words while the vote goes in.
- `mode:` (symbol) - one of inline|popover|dialog, default "inline" - Where the poll runs: :inline, :popover or :dialog.
- `multiple:` (boolean) - default false - Lets a person choose several options; square indicators.
- `name:` (string) - default "choice" - The field the chosen value posts as (name[] with multiple:).
- `open:` (boolean) - default false - With :popover or :dialog, renders the overlay open.
- `question:` (string) - required - The poll's question: the heading inline, the overlay's title.
- `submit:` (string) - default "Submit Vote" - The submit button's words.
- `success_description:` (string) - default "Your vote has been recorded" - The thank-you's line.
- `success_duration:` (integer) - default 1500 - How long the thank-you shows, in ms.
- `success_title:` (string) - default "Thanks for voting!" - The thank-you's heading.
- `title_tag:` (symbol) - one of h1|h2|h3|h4|h5|h6, default "h3" - The inline question's and the thank-you's heading element.
- `trigger_label:` (string) - default "Poll" - The overlay trigger's words, before the vote pill.
- `url:` (string) - Where the vote posts, once it is recorded: a hidden form beside the poll.
- `value:` (any) - The value (or, with multiple:, the values) chosen on load.
- `voted:` (boolean) - default false - Renders the poll already voted: options locked, results shown.
- `votes:` (any) - default {} - Vote counts by option value, before this person's vote.
Slots: options (One choice: value: (what the poll selects), label:, description: (a muted line under it), disabled: (never selectable); the block is a leading icon; class: lands on the option.; many; with_option yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-poll-widget` - The root: the inline poll, or the trigger and the overlay that holds it | states: data-mode=inline|popover|dialog (always)
- PART `cult-ui-poll-widget-count` - The trigger's pill: the vote total, gone while there are none
- PART `cult-ui-poll-widget-content` - The poll's frame inside the page, popover or dialog; it swaps the poll for the thank-you | states: data-phase=idle|voting|results|success (always); data-voted (present once the person has voted (the results show)); data-multiple (present with multiple:)
- PART `cult-ui-poll-widget-poll` - The question (inline), the options, the results row and the submit row
- PART `cult-ui-poll-widget-question` - The inline question and its description
- PART `cult-ui-poll-widget-title` - The inline question's heading (title_tag:)
- PART `cult-ui-poll-widget-description` - The muted line under the inline question
- PART `cult-ui-poll-widget-options` - The role=listbox column of options; arrow keys move between them
- PART `cult-ui-poll-widget-option` - One role=option button | states: data-state=idle|selected|voted (always); data-selected (present while chosen (aria-selected follows)); data-disabled (present while it cannot be chosen) | vars: --cult-ui-poll-widget-percentage (its share of the votes, the bar's width (the controller sets it))
- PART `cult-ui-poll-widget-progress` - The bar behind the option, growing to its share once voted
- PART `cult-ui-poll-widget-row` - The option's indicator, icon, words and percentage
- PART `cult-ui-poll-widget-indicator` - The round (square with multiple:) mark that fills and checks while chosen
- PART `cult-ui-poll-widget-icon` - The option's leading icon, from the slot's block
- PART `cult-ui-poll-widget-label` - The option's words
- PART `cult-ui-poll-widget-option-description` - The muted line under the option's words
- PART `cult-ui-poll-widget-percentage` - The option's share of the votes, shown once voted
- PART `cult-ui-poll-widget-results` - The vote total, and "You voted" once voted
- PART `cult-ui-poll-widget-total` - The chart mark and the vote total
- PART `cult-ui-poll-widget-voted` - "You voted", shown once voted
- PART `cult-ui-poll-widget-submit` - The inline and popover submit row, gone once voted
- PART `cult-ui-poll-widget-faces` - The submit button's two faces: its words, and the spinner with loading_text:
- PART `cult-ui-poll-widget-face` - One face of the submit button
- PART `cult-ui-poll-widget-spinner` - The ring that turns while the vote goes in
- PART `cult-ui-poll-widget-success` - The thank-you that replaces the poll after the results
- PART `cult-ui-poll-widget-check` - The thank-you's check mark
- PART `cult-ui-poll-widget-success-text` - The thank-you's words
- PART `cult-ui-poll-widget-success-title` - The thank-you's heading (success_title:)
- PART `cult-ui-poll-widget-success-description` - The thank-you's line (success_description:)
- PART `cult-ui-poll-widget-success-choice` - "You voted for:" and the chosen options
- PART `cult-ui-poll-widget-success-total` - The total votes under the thank-you
- PART `cult-ui-poll-widget-form` - The hidden form a url: poll posts
- WIRING content: `community--cult-ui-poll-widget` registers; values root, mode, value, multiple, disabled, voted, auto_collapse_delay, success_duration, labels
- WIRING options: `poetry--core--roving-focus` registers; values orientation, manage_tabindex, loop; actions keydown on keydown
- WIRING option: `community--cult-ui-poll-widget` actions select on click; targets option
- BEHAVIOR roving_focus (on options) - Arrow, Home and End keys move focus across the group's items.
- RULE: Options via with_option(value:, label:, description:, disabled:) with an optional block for a leading icon; value: is what the poll selects and posts.
- RULE: mode: :inline (the default) renders the poll in place; :popover and :dialog render a ghost trigger (trigger_label:, the vote total in a pill) that opens it in Poetry's popover or dialog.
- RULE: votes: is a Hash of option value => count before this person's vote; the vote adds one to each pick, then the percentages, bars, total and "You voted" show. voted: true renders the results at once.
- RULE: After the vote, auto_collapse_delay: (ms) later the thank-you replaces the poll for success_duration: (ms); inline returns to the results, a popover or dialog closes. 0 shows the thank-you at once and keeps it.
- RULE: Record the vote with url: (a form that posts name:, or name[] with multiple:), or listen for community--cult-ui-poll-widget:vote (detail.value) on the root; :change fires on every pick.
