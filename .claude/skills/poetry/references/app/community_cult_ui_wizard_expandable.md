# community_cult_ui_wizard_expandable - This application's own components

Components the app defines on the Poetry DSL, rendered with the
helper named in each heading. Same contract as the gem families:
`RULE` lines are constraints, options are keywords, content is the
block.

## community_cult_ui_wizard_expandable (`cult_ui_wizard_expandable`)

Class: Community::CultUiWizardExpandable::Component - BEM block `community-cult_ui_wizard_expandable`.
Slot REQUIRED: with_step (at least one step) - a call without it raises.
- `active:` (string) - The value of the step rendered open; blank renders the wizard closed.
- `back_label:` (string) - Back's words; "Back" when blank.
- `badge:` (string) - The words of the outline badge above the wizard; none when blank.
- `complete_label:` (string) - The last step's button words; "Finish" when blank.
- `label:` (string) - The step tabs' accessible name; "Wizard steps" when blank.
- `navigation:` (boolean) - default true - Renders each step's Back and Next (or Finish) footer.
- `next_label:` (string) - Next's words; "Next" when blank.
- `validate_back:` (boolean) - default false - Checks the step being left on backward moves too; they move freely by default.
Slots: steps (One step: value: (its key), title:, description:; the block is the step's content above its footer.; many; with_step yields NOTHING to the block - no |param|, write content directly; with_step keywords: value:, title:, description: ONLY).
- PART `cult-ui-wizard-expandable` - The wizard with its badge above | states: data-open (a step's panel is showing); data-closed (only the step rail shows); data-complete (Finish has been pressed)
- PART `cult-ui-wizard-expandable-shell` - The rounded, shadowed box: the step rail above the panel
- PART `cult-ui-wizard-expandable-rail` - The step rail: Poetry's scroll area under the edge fades | states: data-fade-left (more steps lie to the left); data-fade-right (more steps lie to the right)
- PART `cult-ui-wizard-expandable-fade` - The aria-hidden layer whose edges fade the rail
- PART `cult-ui-wizard-expandable-list` - The tablist of step tabs inside the scroll area
- PART `cult-ui-wizard-expandable-tab` - One step's tab: its number and title | states: data-active (the step the wizard shows, or showed before a collapse)
- PART `cult-ui-wizard-expandable-number` - The step's round number chip, tinted while its step is active
- PART `cult-ui-wizard-expandable-label` - The step's title in its tab
- PART `cult-ui-wizard-expandable-panel` - The clipping panel whose height springs open, between steps and shut
- PART `cult-ui-wizard-expandable-inner` - The padded box the panel measures
- PART `cult-ui-wizard-expandable-well` - The muted well that holds the open step
- PART `cult-ui-wizard-expandable-step` - One step's tabpanel; only the open step's shows | states: data-leaving (the step is fading out before the next one shows); data-entering (the step's parts are rising in)
- PART `cult-ui-wizard-expandable-intro` - The step's title and description
- PART `cult-ui-wizard-expandable-title` - The step's title
- PART `cult-ui-wizard-expandable-description` - The step's description
- PART `cult-ui-wizard-expandable-content` - The step's own content
- PART `cult-ui-wizard-expandable-nav` - The step's footer
- PART `cult-ui-wizard-expandable-buttons` - The footer's fieldset holding Back and Next or Finish
- WIRING root: `community--cult-ui-wizard-expandable` registers; values invalid, validate_back; actions command on command
- WIRING shell: `community--cult-ui-wizard-expandable` actions keydown on keydown, check on input, check on change; targets shell
- WIRING rail: `community--cult-ui-wizard-expandable` targets rail
- WIRING panel: `community--cult-ui-wizard-expandable` targets panel
- WIRING inner: `community--cult-ui-wizard-expandable` targets inner
- WIRING step: `community--cult-ui-wizard-expandable` targets step
- WIRING tab: `community--cult-ui-wizard-expandable` actions select on click, key on keydown; targets tab
- WIRING back: `community--cult-ui-wizard-expandable` actions back on click
- WIRING next: `community--cult-ui-wizard-expandable` actions next on click; targets next
- WIRING finish: `community--cult-ui-wizard-expandable` actions complete on click; targets finish
- RULE: Each with_step takes value: (the step's key, what active: and the events name), title: (the tab's label and the step's heading), description: and a block, the step's content above its Back and Next footer.
- RULE: Validation is the step's own fields: required, type, pattern and minlength on inputs, aria-required="true" on a select, data-cult-ui-wizard-expandable-min-words on a textarea. Moving forward from an invalid step focuses its first invalid field; Back never checks.
- RULE: Listen for community--cult-ui-wizard-expandable:complete (Finish), :navigate (cancelable, before a checked move), :blocked and :change ({ expanded, active }).
- RULE: data-cult-ui-wizard-expandable-echo: a field id shows that field's value (a review step); -when: complete or incomplete shows an element only in that state.
- RULE: Page buttons drive it with command: and commandfor: its id: --toggle, --open (value: a step's value), --reset, --next, --back and --complete.
