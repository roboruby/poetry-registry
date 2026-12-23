# community_cult_ui_onboarding - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_onboarding (`cult_ui_onboarding`)

Class: Community::CultUiOnboarding::Component - BEM block `community-cult_ui_onboarding`.
Slot REQUIRED: with_step (at least one step) - a call without it raises.
- `back_label:` (string) - The back button's words; "Back" when blank.
- `complete_label:` (string) - The last step's button's words; "Start Creating" when blank.
- `indicator:` (symbol) - one of dots|pills, default "dots" - The step indicator: :dots or :pills.
- `next_label:` (string) - The next button's words; "Next" when blank.
- `step:` (integer) - default 1 - The step shown when the page arrives, from 1.
- `sub_step:` (integer) - default 0 - The tab of that step's feature carousel shown when the page arrives, from 0.
Slots: steps (One step: title: and description: head it while it shows; the block is its content. class: and other attributes land on the step's element.; many; with_step yields NOTHING to the block - no |param|, write content directly).
- PART `cult-ui-onboarding` - The root: a bordered card on the background | states: data-state (the step shown, step-1, step-2 and on (written by the controller))
- PART `cult-ui-onboarding-header` - The centred header: the steps' headings over the indicator
- PART `cult-ui-onboarding-heading` - One step's title and description, hidden unless it is the step shown
- PART `cult-ui-onboarding-title` - A step's title
- PART `cult-ui-onboarding-description` - A step's description
- PART `cult-ui-onboarding-indicator-frame` - The room above the indicator
- PART `cult-ui-onboarding-indicator` - The step indicator, a progress bar of the steps
- PART `cult-ui-onboarding-dot` - A step's dot or pill | states: data-state=active|completed|inactive (always)
- PART `cult-ui-onboarding-steps` - The room the steps take, 280 px tall at least
- PART `cult-ui-onboarding-step` - One step's content, hidden unless it is the step shown | states: data-state=active|inactive (always)
- PART `cult-ui-onboarding-navigation` - The back button and the next or complete button
- PART `cult-ui-onboarding-feature` - feature_carousel: the tabs beside the picture
- PART `cult-ui-onboarding-tabs` - The feature tabs
- PART `cult-ui-onboarding-tab` - A feature's tab: its icon, its title and, while chosen, its description | states: data-state=active|inactive (always)
- PART `cult-ui-onboarding-tab-icon` - A tab's icon
- PART `cult-ui-onboarding-tab-text` - A tab's title and description
- PART `cult-ui-onboarding-tab-title` - A tab's title
- PART `cult-ui-onboarding-tab-description` - A tab's description, shown while the tab is chosen
- PART `cult-ui-onboarding-stage` - The column the picture sits in
- PART `cult-ui-onboarding-frame` - The picture's 4:3 frame
- PART `cult-ui-onboarding-image` - A feature's picture, hidden unless its tab is chosen
- PART `cult-ui-onboarding-question` - questions: one question, hidden unless it is the one shown
- PART `cult-ui-onboarding-question-head` - A question's number and title
- PART `cult-ui-onboarding-question-number` - A question's number
- PART `cult-ui-onboarding-question-title` - A question's title
- PART `cult-ui-onboarding-question-foot` - The way back to the question before, and where the question is
- PART `cult-ui-onboarding-question-note` - "Question 1 of 2"
- PART `cult-ui-onboarding-group` - choice_group: the choices, a radio group in a grid
- PART `cult-ui-onboarding-choice` - A choice: a label round its hidden radio | states: data-state=selected|unselected (always)
- PART `cult-ui-onboarding-choice-input` - A choice's radio, visually hidden
- PART `cult-ui-onboarding-choice-icon` - A choice's icon
- PART `cult-ui-onboarding-choice-label` - A choice's words
- PART `cult-ui-onboarding-tips` - tips: the list beside the picture
- PART `cult-ui-onboarding-tips-body` - The column the list sits in
- PART `cult-ui-onboarding-tips-list` - The list and its title
- PART `cult-ui-onboarding-tips-title` - The list's title
- PART `cult-ui-onboarding-tips-items` - The numbered list
- PART `cult-ui-onboarding-tip` - A tip
- PART `cult-ui-onboarding-tip-number` - A tip's number
- PART `cult-ui-onboarding-tip-text` - A tip's words
- PART `cult-ui-onboarding-tips-stage` - The column the tips' picture sits in
- PART `cult-ui-onboarding-tips-frame` - The tips' picture's frame, 16:9 and 4:3 from 768 px
- PART `cult-ui-onboarding-tips-image` - The tips' picture
- WIRING root: `community--cult-ui-onboarding` registers
- WIRING heading: `community--cult-ui-onboarding` targets heading
- WIRING indicator: `community--cult-ui-onboarding` targets indicator
- WIRING dot: `community--cult-ui-onboarding` targets dot
- WIRING step: `community--cult-ui-onboarding` targets step
- WIRING image: `community--cult-ui-onboarding` targets image
- WIRING question: `community--cult-ui-onboarding` targets question
- WIRING tab: `community--cult-ui-onboarding` actions select on click, key on keydown; targets tab
- WIRING group: `community--cult-ui-onboarding` actions choose on change; targets group
- WIRING question_back: `community--cult-ui-onboarding` actions previousQuestion on click
- WIRING back: `community--cult-ui-onboarding` actions back on click; targets back
- WIRING next: `community--cult-ui-onboarding` actions next on click; targets next
- WIRING complete: `community--cult-ui-onboarding` actions complete on click; targets complete
- RULE: Each with_step(title:, description:) { ... } is a step; its block is the step's content, usually one of the parts: feature_carousel(features), questions(list), choice_group(...) or tips(items, image:).
- RULE: feature_carousel takes [{ icon:, title:, description:, image:, alt: }]: its tabs are the step's sub-steps, which Next walks before it leaves the step and Back returns to from the step after.
- RULE: questions takes [{ title:, name:, label:, choices:, value:, required:, columns: }], one shown at a time; a choice moves on after 0.3 s, the last question's to the next step. A choice is { value:, label:, icon: }.
- RULE: required: true on a choice group (or a question) keeps Next disabled on its step until something is chosen.
- RULE: Put it in poetry_dialog(show_close_button: false): the step's title names the dialog, the dialog's own header is not drawn, and the complete button closes it.
- RULE: Listen for community--cult-ui-onboarding:change ({ step, subStep }) and :complete; a choice is a native radio, so its change event bubbles and a surrounding form posts it under name:.
